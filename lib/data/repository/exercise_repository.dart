import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/exercises.dart';

/// Thrown when adding an exercise whose name is already used.
class DuplicateExerciseException implements Exception {
  const DuplicateExerciseException(this.name);

  final String name;

  @override
  String toString() => 'An exercise named "$name" already exists.';
}

/// Reads and writes exercises. Interface between screens and DB.
class ExerciseRepository {
  ExerciseRepository(this._db);

  final AppDatabase _db;

  /// Saves a new exercise and returns its id.
  Future<int> addExercise({
    required String name,
    required ExerciseCategory category,
  }) {
    /// Spaces around [name] are removed.
    final trimmedName = name.trim();

    return _db.transaction(() async {
      // Archived exercises count too. Compared in Dart because SQLite only
      // ignores case for A to Z, not for accented letters.
      final exercises = await _db.select(_db.exercises).get();
      final isDuplicate = exercises.any(
        (exercise) => exercise.name.toLowerCase() == trimmedName.toLowerCase(),
      );
      if (isDuplicate) throw DuplicateExerciseException(trimmedName);

      return _db
          .into(_db.exercises)
          .insert(
            ExercisesCompanion.insert(name: trimmedName, category: category),
          );
    });
  }

  /// The exercises that aren't archived, from A to Z.
  ///
  /// Sends the list straight away, then again each time an exercise changes.
  Stream<List<Exercise>> watchExercises() {
    final query = _db.select(_db.exercises)
      ..where((exercise) => exercise.archived.equals(false))
      // Without lower(), SQLite puts "Squat" before "bench press".
      ..orderBy([(exercise) => OrderingTerm.asc(exercise.name.lower())]);
    return query.watch();
  }
}
