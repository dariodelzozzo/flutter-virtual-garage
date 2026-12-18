import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'package:virtual_garage/database/migration_manager.dart';
import 'package:virtual_garage/database/migrations/migrations.dart';

class DatabaseService {
  static const databaseName = 'virtual_garage.db';

  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  // Singleton
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Init DB
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), databaseName);
    return await const MigrationManager(migrations).open(path);
  }

  /// Closes the DB. It is reopened on the next request.
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  /// Runs [action] in a transaction: all its changes are saved together, or,
  /// if it throws, none of them is (rollback) and the error is rethrown.
  /// Inside [action] use only `txn`, never the methods of this class: they
  /// would wait for the transaction to end, which never happens (deadlock).
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;
    return await db.transaction(action);
  }

  // Generic method to insert a record
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return await db.insert(table, values);
  }

  // Generic method to get all the records, or only the ones matching [where].
  // Each ? in [where] is replaced by a value of [whereArgs], in order.
  Future<List<Map<String, dynamic>>> getAll(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    final db = await database;
    return await db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
  }

  // Generic method to find a record by ID
  Future<Map<String, dynamic>?> getById(String table, int id) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db.query(table, where: "id = ?", whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }

  // Generic method to update a record
  Future<int> update(String table, Map<String, dynamic> values, int id) async {
    final db = await database;
    return await db.update(table, values, where: "id = ?", whereArgs: [id]);
  }

  // Generic method to delete a record
  Future<int> delete(String table, int id) async {
    final db = await database;
    return await db.delete(table, where: "id = ?", whereArgs: [id]);
  }
}
