import 'package:drift/drift.dart';

import 'exercises.dart';
import 'sessions.dart';

/// The weight and reps logged for an exercise in a session.
class ExerciseSets extends Table {
  late final id = integer().autoIncrement()();
  late final sessionId = integer().references(Sessions, #id)();
  late final exerciseId = integer().references(Exercises, #id)();

  /// The order of this set within its session: 1, 2, 3...
  late final position = integer()();

  /// In kilograms. Zero is allowed for bodyweight exercises.
  late final Column<double> weight = real().check(
    weight.isBiggerOrEqualValue(0),
  )();
  late final Column<int> reps = integer().check(reps.isBiggerThanValue(0))();
}
