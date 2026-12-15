import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/models/document.dart';

class DatabaseService {
  static const databaseName = 'virtual_garage.db';
  final int version = 1;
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
    return await openDatabase(
      path,
      version: version,
      onCreate: (db, version) async {
        await _createTables(db);
      },
    );
  }

  // Create all tables from models
  Future<void> _createTables(Database db) async {
    // Models list to create tables
    List<String> createStatements = [
      Vehicle.empty().createTableStatement,
      Document.empty().createTableStatement,
      // Add all the needed models...
    ];
    for (var statement in createStatements) {
      await db.execute(statement);
    }
  }

  // Metodo generico per l'inserimento
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return await db.insert(table, values, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Metodo generico per la query di tutti gli elementi
  Future<List<Map<String, dynamic>>> getAll(String table) async {
    final db = await database;
    return await db.query(table);
  }

  // Metodo generico per la ricerca per ID
  Future<Map<String, dynamic>?> getById(String table, int id) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db.query(table, where: "id = ?", whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }

  // Metodo generico per aggiornare un record
  Future<int> update(String table, Map<String, dynamic> values, int id) async {
    final db = await database;
    return await db.update(table, values, where: "id = ?", whereArgs: [id]);
  }

  // Metodo generico per eliminare un record
  Future<int> delete(String table, int id) async {
    final db = await database;
    return await db.delete(table, where: "id = ?", whereArgs: [id]);
  }
}
