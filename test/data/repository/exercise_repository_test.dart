import 'package:drift/drift.dart' show InvalidDataException, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plus_lift/data/database.dart';
import 'package:plus_lift/data/repository/exercise_repository.dart';
import 'package:plus_lift/data/tables/exercises.dart';

void main() {
  late AppDatabase db;
  late ExerciseRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = ExerciseRepository(db);
  });
  tearDown(() => db.close());

  Future<List<String>> listedNames() async {
    final exercises = await repository.watchExercises().first;
    return [for (final exercise in exercises) exercise.name];
  }

  test('adds an exercise, removing spaces around its name', () async {
    final id = await repository.addExercise(
      name: '  Bench press ',
      category: ExerciseCategory.chest,
    );

    final exercise = (await repository.watchExercises().first).single;
    expect(exercise.id, id);
    expect(exercise.name, 'Bench press');
    expect(exercise.category, ExerciseCategory.chest);
  });

  test('rejects a name that is only spaces', () async {
    await expectLater(
      () =>
          repository.addExercise(name: '   ', category: ExerciseCategory.arms),
      throwsA(isA<InvalidDataException>()),
    );
    expect(await listedNames(), isEmpty);
  });

  test('rejects a name already used, ignoring case and spaces', () async {
    await repository.addExercise(
      name: 'Bench press',
      category: ExerciseCategory.chest,
    );

    await expectLater(
      repository.addExercise(
        name: ' BENCH Press ',
        category: ExerciseCategory.chest,
      ),
      throwsA(isA<DuplicateExerciseException>()),
    );
    expect(await listedNames(), ['Bench press']);
  });

  test('ignores case for accented letters too', () async {
    await repository.addExercise(
      name: 'Élévation',
      category: ExerciseCategory.shoulders,
    );

    await expectLater(
      repository.addExercise(
        name: 'élévation',
        category: ExerciseCategory.shoulders,
      ),
      throwsA(isA<DuplicateExerciseException>()),
    );
  });

  test('rejects the name of an archived exercise', () async {
    await repository.addExercise(
      name: 'Plank',
      category: ExerciseCategory.core,
    );
    await db
        .update(db.exercises)
        .write(const ExercisesCompanion(archived: Value(true)));

    await expectLater(
      repository.addExercise(name: 'plank', category: ExerciseCategory.core),
      throwsA(isA<DuplicateExerciseException>()),
    );
  });

  test('lists exercises from A to Z, ignoring upper and lower case', () async {
    for (final name in ['Squat', 'bench press', 'Deadlift']) {
      await repository.addExercise(name: name, category: ExerciseCategory.legs);
    }

    expect(await listedNames(), ['bench press', 'Deadlift', 'Squat']);
  });

  test('leaves out archived exercises', () async {
    await db
        .into(db.exercises)
        .insert(
          ExercisesCompanion.insert(
            name: 'Old exercise',
            category: ExerciseCategory.back,
            archived: const Value(true),
          ),
        );
    expect(await listedNames(), isEmpty);
  });

  test('sends a new list when an exercise is added', () async {
    final lengths = repository.watchExercises().map((list) => list.length);
    final expectation = expectLater(lengths, emitsInOrder([0, 1]));

    // Wait for the first, empty list before adding.
    await repository.watchExercises().first;
    await repository.addExercise(
      name: 'Plank',
      category: ExerciseCategory.core,
    );

    await expectation;
  });
}
