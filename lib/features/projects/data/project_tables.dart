import 'package:drift/drift.dart';

@DataClassName('ProjectRow')
class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  TextColumn get snapshot => text()();
}

@DataClassName('ProjectPackage')
class ProjectPackages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get latest => text().nullable()();
  DateTimeColumn get publishedAt => dateTime().nullable()();
  BoolColumn get discontinued => boolean().nullable()();
  BoolColumn get checked => boolean().withDefault(const Constant(false))();
  BoolColumn get pending => boolean().withDefault(const Constant(false))();
  BoolColumn get unavailable => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastCheckedAt => dateTime().nullable()();
  DateTimeColumn get nextCheckAt => dateTime().nullable()();
}

@DataClassName('ProjectSdkFeed')
class ProjectSdkFeeds extends Table {
  TextColumn get name => text()();
  TextColumn get version => text()();
  TextColumn get bundledDart => text().nullable()();
  DateTimeColumn get checkedAt => dateTime()();
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {name};
}
