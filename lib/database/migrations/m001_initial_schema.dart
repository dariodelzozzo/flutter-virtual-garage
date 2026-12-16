import 'package:sqflite/sqflite.dart';
import 'package:virtual_garage/database/migrations/migration.dart';

/// Creates vehicles, documents and their types, with the default types.
class M001InitialSchema extends Migration {
  const M001InitialSchema();

  // Default types (code -> name)
  static const _vehicleTypes = {
    'car': 'Auto',
    'motorcycle': 'Moto',
    'van': 'Furgone',
    'camper': 'Camper',
    'bicycle': 'Bicicletta',
    'kick_scooter': 'Monopattino',
    'boat': 'Barca',
    'other': 'Altro',
  };
  static const _documentTypes = {
    'insurance': 'Assicurazione',
    'road_tax': 'Bollo',
    'inspection': 'Revisione',
    'registration': 'Libretto',
    'other': 'Altro',
  };

  @override
  Future<void> up(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE vehicle_types (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        createDate TEXT NOT NULL,
        writeDate TEXT,
        code TEXT UNIQUE,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE document_types (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        createDate TEXT NOT NULL,
        writeDate TEXT,
        code TEXT UNIQUE,
        name TEXT NOT NULL
      )
    ''');

    // SET NULL: deleting a type keeps its vehicles, but without a type.
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        createDate TEXT NOT NULL,
        writeDate TEXT,
        vehicleTypeId INTEGER REFERENCES vehicle_types (id) ON DELETE SET NULL,
        name TEXT NOT NULL,
        licensePlate TEXT,
        brand TEXT,
        model TEXT,
        registrationDate TEXT,
        notes TEXT,
        archivedAt TEXT
      )
    ''');

    // CASCADE: deleting a vehicle also deletes its documents.
    // RESTRICT: a type used by at least one document cannot be deleted.
    await db.execute('''
      CREATE TABLE documents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        createDate TEXT NOT NULL,
        writeDate TEXT,
        vehicleId INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
        documentTypeId INTEGER NOT NULL
          REFERENCES document_types (id) ON DELETE RESTRICT,
        name TEXT NOT NULL,
        documentNumber TEXT,
        issueDate TEXT,
        dueDate TEXT,
        amountCents INTEGER,
        notes TEXT,
        archivedAt TEXT
      )
    ''');

    await _insertTypes(db, 'vehicle_types', _vehicleTypes);
    await _insertTypes(db, 'document_types', _documentTypes);
  }

  Future<void> _insertTypes(
    DatabaseExecutor db,
    String table,
    Map<String, String> types,
  ) async {
    final now = DateTime.now().toIso8601String();
    for (final type in types.entries) {
      await db.insert(table, {
        'createDate': now,
        'code': type.key,
        'name': type.value,
      });
    }
  }
}
