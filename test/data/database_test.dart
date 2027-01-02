import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plus_lift/data/database.dart';
import 'package:plus_lift/data/tables/exercises.dart';

void main() {
  late AppDatabase db;

  // Each test gets a new, empty database that lives only in memory.
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> addExercise() => db
      .into(db.exercises)
      .insert(
        ExercisesCompanion.insert(
          name: 'Bench press',
          category: ExerciseCategory.chest,
        ),
      );

  Future<int> addSession() => db
      .into(db.sessions)
      .insert(SessionsCompanion.insert(startedAt: DateTime(2027, 1, 2, 18)));

  Future<int> addSet({
    required int sessionId,
    required int exerciseId,
    double weight = 22.25,
    int reps = 8,
  }) => db
      .into(db.exerciseSets)
      .insert(
        ExerciseSetsCompanion.insert(
          sessionId: sessionId,
          exerciseId: exerciseId,
          position: 1,
          weight: weight,
          reps: reps,
        ),
      );

  test('saves an exercise with its category, not archived', () async {
    await addExercise();

    final exercise = await db.select(db.exercises).getSingle();
    expect(exercise.name, 'Bench press');
    expect(exercise.category, ExerciseCategory.chest);
    expect(exercise.archived, isFalse);
  });

  test('rejects two exercises with the same name, ignoring case', () async {
    await addExercise();

    await expectLater(
      db
          .into(db.exercises)
          .insert(
            ExercisesCompanion.insert(
              name: 'BENCH PRESS',
              category: ExerciseCategory.chest,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('a new session has no end time', () async {
    await addSession();

    final session = await db.select(db.sessions).getSingle();
    expect(session.startedAt, DateTime(2027, 1, 2, 18));
    expect(session.endedAt, isNull);
  });

  test('saves a set with a two-decimal weight', () async {
    final exerciseId = await addExercise();
    final sessionId = await addSession();
    await addSet(sessionId: sessionId, exerciseId: exerciseId);

    final set = await db.select(db.exerciseSets).getSingle();
    expect(set.sessionId, sessionId);
    expect(set.exerciseId, exerciseId);
    expect(set.position, 1);
    expect(set.weight, 22.25);
    expect(set.reps, 8);
  });

  test('rejects a negative weight and zero reps', () async {
    final exerciseId = await addExercise();
    final sessionId = await addSession();

    await expectLater(
      addSet(sessionId: sessionId, exerciseId: exerciseId, weight: -1),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      addSet(sessionId: sessionId, exerciseId: exerciseId, reps: 0),
      throwsA(isA<SqliteException>()),
    );
  });

  test('rejects a set whose session does not exist', () async {
    final exerciseId = await addExercise();

    await expectLater(
      addSet(sessionId: 999, exerciseId: exerciseId),
      throwsA(isA<SqliteException>()),
    );
  });

  test('refuses to delete an exercise that has logged sets', () async {
    final exerciseId = await addExercise();
    final sessionId = await addSession();
    await addSet(sessionId: sessionId, exerciseId: exerciseId);

    await expectLater(
      db.delete(db.exercises).go(),
      throwsA(isA<SqliteException>()),
    );
  });
}
