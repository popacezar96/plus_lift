import 'package:drift/drift.dart';

/// One gym visit.
class Sessions extends Table {
  late final id = integer().autoIncrement()();
  late final startedAt = dateTime()();

  /// Null while the session is still in progress.
  late final endedAt = dateTime().nullable()();
}
