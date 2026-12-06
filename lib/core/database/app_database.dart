import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DataClassName('ApplicationRow')
class Applications extends Table {
  TextColumn get id => text()();
  TextColumn get company => text()();
  TextColumn get position => text()();

  /// Index of `ApplicationStatus`.
  IntColumn get status => integer()();
  DateTimeColumn get appliedAt => dateTime()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get followUpAt => dateTime().nullable()();

  /// Last local or remote modification; used for last-write-wins sync.
  DateTimeColumn get updatedAt => dateTime()();

  /// Soft delete so deletions can be synced (tombstone).
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// False while local changes have not been pushed yet.
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Applications])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
