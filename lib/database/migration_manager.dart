import 'package:sqflite/sqflite.dart';
import 'package:virtual_garage/database/migrations/migration.dart';

/// Opens a database and runs the migrations it is still missing.
///
/// SQLite stores the version inside the database file. sqflite compares it with
/// [latestVersion] and runs the migrations in a single transaction: if one of
/// them fails, everything is rolled back and the data stays as it was.
class MigrationManager {
  const MigrationManager(this.migrations);

  final List<Migration> migrations;

  int get latestVersion => migrations.length;

  Future<Database> open(String path) {
    return openDatabase(
      path,
      version: latestVersion,
      // Foreign keys must be off while migrating: recreating a table would
      // otherwise trigger ON DELETE CASCADE and delete the linked records.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = OFF'),
      // Without onCreate, sqflite calls onUpgrade for new databases too,
      // starting from version 0.
      onUpgrade: _migrate,
      // Without this, sqflite would silently lower the version.
      onDowngrade: (db, oldVersion, newVersion) =>
          throw DatabaseTooNewException(oldVersion, newVersion),
      // SQLite needs foreign keys to be enabled every time the DB opens.
      onOpen: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _migrate(Database db, int oldVersion, int newVersion) async {
    // Version 1 is migrations[0], so the first missing one is at [oldVersion].
    for (final migration in migrations.skip(oldVersion)) {
      await migration.up(db);
    }

    // Foreign keys were off: check that no link was broken in the meantime.
    final brokenLinks = await db.rawQuery('PRAGMA foreign_key_check');
    if (brokenLinks.isNotEmpty) {
      throw StateError('Migration left broken foreign keys: $brokenLinks');
    }
  }
}

/// The database was created by a newer version of the app.
class DatabaseTooNewException implements Exception {
  const DatabaseTooNewException(this.databaseVersion, this.supportedVersion);

  final int databaseVersion;
  final int supportedVersion;

  @override
  String toString() =>
      'Database version $databaseVersion is newer than the supported version '
      '$supportedVersion: the app must be updated.';
}
