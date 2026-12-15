import 'package:sqflite/sqflite.dart';

/// A single step in the history of the database schema.
///
/// Once a migration has been released it must never be changed: every new
/// change goes into a new migration.
///
/// Use only SQL and fixed values here, never the model classes: models change
/// over time, while a migration must always do the same thing.
abstract class Migration {
  const Migration();

  Future<void> up(DatabaseExecutor db);
}
