import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:virtual_garage/database/migration_manager.dart';
import 'package:virtual_garage/database/migrations/migration.dart';

/// Small migration written directly inside a test.
class _TestMigration extends Migration {
  const _TestMigration(this.statements);

  final List<String> statements;

  @override
  Future<void> up(DatabaseExecutor db) async {
    for (final statement in statements) {
      await db.execute(statement);
    }
  }
}

void main() {
  const createTables = _TestMigration([
    'CREATE TABLE parents (id INTEGER PRIMARY KEY, name TEXT)',
    'CREATE TABLE children (id INTEGER PRIMARY KEY, '
        'parentId INTEGER REFERENCES parents (id) ON DELETE CASCADE)',
  ]);
  const addAge = _TestMigration(['ALTER TABLE parents ADD COLUMN age INTEGER']);
  const fillAge = _TestMigration(['UPDATE parents SET age = 40']);

  late Directory tempDir;
  late String path;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDir = await Directory.systemTemp.createTemp('migration_test');
    path = join(tempDir.path, 'test.db');
  });

  tearDown(() => tempDir.delete(recursive: true));

  /// Creates a version 1 database with a parent and its child.
  Future<void> createVersion1() async {
    final db = await const MigrationManager([createTables]).open(path);
    await db.insert('parents', {'id': 1, 'name': 'Anna'});
    await db.insert('children', {'id': 1, 'parentId': 1});
    await db.close();
  }

  test('a new database runs all the migrations', () async {
    final db =
        await const MigrationManager([createTables, addAge]).open(path);
    addTearDown(db.close);

    expect(await db.getVersion(), 2);
    await db.insert('parents', {'id': 1, 'name': 'Anna', 'age': 30});
  });

  test('an update can skip versions and keeps the data', () async {
    await createVersion1();

    final db = await const MigrationManager([createTables, addAge, fillAge])
        .open(path);
    addTearDown(db.close);

    expect(await db.getVersion(), 3);
    expect(await db.query('parents'), [
      {'id': 1, 'name': 'Anna', 'age': 40},
    ]);
  });

  test('a failed migration rolls everything back', () async {
    await createVersion1();

    const broken = _TestMigration(['DELETE FROM parents', 'NOT VALID SQL']);
    await expectLater(
      const MigrationManager([createTables, addAge, broken]).open(path),
      throwsA(isA<DatabaseException>()),
    );

    final db = await const MigrationManager([createTables]).open(path);
    addTearDown(db.close);
    expect(await db.getVersion(), 1);
    expect(await db.query('parents'), [
      {'id': 1, 'name': 'Anna'},
    ]);
  });

  test('recreating a table keeps the linked records', () async {
    await createVersion1();

    const recreateParents = _TestMigration([
      'CREATE TABLE parents_new (id INTEGER PRIMARY KEY, name TEXT NOT NULL)',
      'INSERT INTO parents_new SELECT id, name FROM parents',
      'DROP TABLE parents',
      'ALTER TABLE parents_new RENAME TO parents',
    ]);
    final db = await const MigrationManager([createTables, recreateParents])
        .open(path);
    addTearDown(db.close);

    expect(await db.query('children'), hasLength(1));

    // Foreign keys are active again after the migrations.
    await db.delete('parents');
    expect(await db.query('children'), isEmpty);
  });

  test('a migration that breaks a link is rejected', () async {
    await createVersion1();

    const breakLink = _TestMigration(['DELETE FROM parents']);
    await expectLater(
      const MigrationManager([createTables, breakLink]).open(path),
      throwsStateError,
    );

    final db = await const MigrationManager([createTables]).open(path);
    addTearDown(db.close);
    expect(await db.query('parents'), hasLength(1));
  });

  test('a database newer than the app is refused and left untouched',
      () async {
    final newer =
        await const MigrationManager([createTables, addAge]).open(path);
    await newer.close();

    await expectLater(
      const MigrationManager([createTables]).open(path),
      throwsA(isA<DatabaseTooNewException>()),
    );

    final db =
        await const MigrationManager([createTables, addAge]).open(path);
    addTearDown(db.close);
    expect(await db.getVersion(), 2);
  });
}
