import 'package:drift/drift.dart';

/// The main body part an exercise trains.
///
/// Saved in the database by name, so renaming a value needs a migration.
enum ExerciseCategory { chest, back, shoulders, arms, legs, core }

/// A movement the user adds by hand, such as "Bench press".
///
/// The index blocks duplicate names. NOCASE ignores case for A to Z only.
@TableIndex.sql(
  'CREATE UNIQUE INDEX exercises_name ON exercises (name COLLATE NOCASE)',
)
class Exercises extends Table {
  late final id = integer().autoIncrement()();
  late final name = text().withLength(min: 1, max: 100)();
  late final category = textEnum<ExerciseCategory>()();

  /// Archived exercises are hidden rather than deleted, so old sessions keep
  /// their history.
  late final archived = boolean().withDefault(const Constant(false))();
}
