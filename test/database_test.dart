import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:virtual_garage/database/database_service.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/models/vehicle_type.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/document_type_repository.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/domain/repository/vehicle_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_type_label.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_type_label.dart';

void main() {
  final vehicles = VehicleRepository();
  final documents = DocumentRepository();
  final vehicleTypes = VehicleTypeRepository();
  final documentTypes = DocumentTypeRepository();
  late Directory tempDir;

  // sqflite only runs on a phone/emulator: tests use the "ffi" version, which
  // runs on the computer. Every test starts from an empty folder.
  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDir = await Directory.systemTemp.createTemp('virtual_garage_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
  });

  tearDown(() async {
    await DatabaseService().close();
    await tempDir.delete(recursive: true);
  });

  Future<int> insertVehicle() => vehicles
      .insertVehicle(Vehicle(name: 'Panda', licensePlate: 'AB123CD'));

  Future<int> insertDocument(int vehicleId) async {
    final type = (await documentTypes.getAllDocumentTypes()).first;
    return documents.insertDocument(Document(
      vehicleId: vehicleId,
      documentTypeId: type.id!,
      name: 'Polizza',
      dueDate: DateTime(2026, 12, 31, 18, 30),
      documentNumber: 'n. 123',
      amountCents: 45050,
    ));
  }

  test('a new database contains the default types', () async {
    final vehicleCodes =
        (await vehicleTypes.getAllVehicleTypes()).map((t) => t.code);
    final documentCodes =
        (await documentTypes.getAllDocumentTypes()).map((t) => t.code);

    expect(vehicleCodes, [
      'car',
      'motorcycle',
      'van',
      'camper',
      'bicycle',
      'kick_scooter',
      'boat',
      'other',
    ]);
    expect(documentCodes,
        ['insurance', 'road_tax', 'inspection', 'registration', 'other']);
  });

  test('every default type is translated', () async {
    final english = lookupAppLocalizations(const Locale('en'));

    // Without a translation the label would be the Italian name from the DB.
    for (final type in await vehicleTypes.getAllVehicleTypes()) {
      expect(vehicleTypeLabel(english, type), isNot(type.name));
    }
    for (final type in await documentTypes.getAllDocumentTypes()) {
      expect(documentTypeLabel(english, type), isNot(type.name));
    }
  });

  test('a document is read back as it was saved', () async {
    final id = await insertDocument(await insertVehicle());
    final document = (await documents.getDocumentById(id))!;

    expect(document.name, 'Polizza');
    expect(document.dueDate, DateTime(2026, 12, 31));
    expect(document.documentNumber, 'n. 123');
    expect(document.amountCents, 45050);
    expect(document.archivedAt, isNull);
  });

  test('a document can have no due date', () async {
    final type = (await documentTypes.getAllDocumentTypes()).first;
    final id = await documents.insertDocument(Document(
      vehicleId: await insertVehicle(),
      documentTypeId: type.id!,
      name: 'Libretto',
    ));

    expect((await documents.getDocumentById(id))!.dueDate, isNull);
  });

  test('active documents are sorted by due date', () async {
    final vehicleId = await insertVehicle();
    final otherVehicleId = await insertVehicle();
    final typeId = (await documentTypes.getAllDocumentTypes()).first.id!;

    Future<void> insert(String name, int vehicleId,
            {DateTime? dueDate, DateTime? archivedAt}) =>
        documents.insertDocument(Document(
          vehicleId: vehicleId,
          documentTypeId: typeId,
          name: name,
          dueDate: dueDate,
          archivedAt: archivedAt,
        ));
    await insert('no due date', vehicleId);
    await insert('second', vehicleId, dueDate: DateTime(2027, 1, 10));
    await insert('first', vehicleId, dueDate: DateTime(2026, 12, 20));
    await insert('archived', vehicleId, archivedAt: DateTime(2026));
    await insert('other vehicle', otherVehicleId);

    final active = await documents.getActiveDocuments(vehicleId);
    expect(active.map((d) => d.name), ['first', 'second', 'no due date']);
  });

  Document renewalOf(Document old) => Document(
        vehicleId: old.vehicleId,
        documentTypeId: old.documentTypeId,
        name: old.name,
        dueDate: DateTime(2027, 12, 31),
      );

  test('renewing a document archives the old one', () async {
    final vehicleId = await insertVehicle();
    final oldId = await insertDocument(vehicleId);
    final old = (await documents.getDocumentById(oldId))!;

    final newId = await documents.renewDocument(oldId, renewalOf(old));

    final archived = (await documents.getDocumentById(oldId))!;
    expect(archived.archivedAt, isNotNull);
    expect(archived.writeDate, isNotNull);
    expect((await documents.getActiveDocuments(vehicleId)).map((d) => d.id),
        [newId]);
    expect((await documents.getArchivedDocuments(vehicleId)).map((d) => d.id),
        [oldId]);
  });

  test('a failed renewal changes nothing', () async {
    final vehicleId = await insertVehicle();
    final oldId = await insertDocument(vehicleId);
    final old = (await documents.getDocumentById(oldId))!;
    await documents.renewDocument(oldId, renewalOf(old));

    // The old document is already archived: the second renewal fails after
    // inserting the new document, so the transaction must undo the insert.
    await expectLater(
        documents.renewDocument(oldId, renewalOf(old)), throwsException);
    expect(await documents.getActiveDocuments(vehicleId), hasLength(1));
    expect(await documents.getAllDocuments(), hasLength(2));

    // Same for a document that does not exist.
    await expectLater(
        documents.renewDocument(999, renewalOf(old)), throwsException);
    expect(await documents.getAllDocuments(), hasLength(2));
  });

  test('archived documents are sorted from the most recent', () async {
    final vehicleId = await insertVehicle();
    final typeId = (await documentTypes.getAllDocumentTypes()).first.id!;
    Future<void> insert(String name, DateTime? dueDate) =>
        documents.insertDocument(Document(
          vehicleId: vehicleId,
          documentTypeId: typeId,
          name: name,
          dueDate: dueDate,
          archivedAt: DateTime(2026),
        ));
    await insert('2024', DateTime(2024, 5, 1));
    await insert('no due date', null);
    await insert('2025', DateTime(2025, 5, 1));

    final archived = await documents.getArchivedDocuments(vehicleId);
    expect(archived.map((d) => d.name), ['2025', '2024', 'no due date']);
  });

  test('a vehicle is read back as it was saved', () async {
    final archivedAt = DateTime(2026, 12, 15, 10, 30);
    final id = await vehicles.insertVehicle(Vehicle(
      name: 'Panda',
      licensePlate: 'AB123CD',
      brand: 'Fiat',
      model: 'Panda 1.2',
      registrationDate: DateTime(2015, 3, 8),
      notes: 'Garage 2',
      archivedAt: archivedAt,
    ));
    final vehicle = (await vehicles.getVehicleById(id))!;

    expect(vehicle.brand, 'Fiat');
    expect(vehicle.model, 'Panda 1.2');
    expect(vehicle.registrationDate, DateTime(2015, 3, 8));
    expect(vehicle.notes, 'Garage 2');
    expect(vehicle.archivedAt, archivedAt);
  });

  test('a vehicle can have no license plate', () async {
    final id = await vehicles.insertVehicle(Vehicle(name: 'Bicicletta'));

    expect((await vehicles.getVehicleById(id))!.licensePlate, isNull);
  });

  test('archived vehicles are separated from the active ones', () async {
    await insertVehicle();
    await vehicles.insertVehicle(
        Vehicle(name: 'Punto', archivedAt: DateTime(2026, 12, 16)));

    final active = await vehicles.getActiveVehicles();
    final archived = await vehicles.getArchivedVehicles();

    expect(active.map((v) => v.name), ['Panda']);
    expect(archived.map((v) => v.name), ['Punto']);
  });

  test('updating a vehicle sets writeDate', () async {
    final vehicle = (await vehicles.getVehicleById(await insertVehicle()))!;
    expect(vehicle.writeDate, isNull);

    vehicle.name = 'Punto';
    await vehicles.updateVehicle(vehicle);

    final updated = (await vehicles.getVehicleById(vehicle.id!))!;
    expect(updated.name, 'Punto');
    expect(updated.writeDate, isNotNull);
    expect(updated.createDate, vehicle.createDate);
  });

  test('deleting a vehicle deletes its documents', () async {
    final vehicleId = await insertVehicle();
    await insertDocument(vehicleId);

    await vehicles.deleteVehicle(vehicleId);

    expect(await documents.getAllDocuments(), isEmpty);
  });

  test('a document needs an existing vehicle', () async {
    await expectLater(insertDocument(999), throwsA(isA<DatabaseException>()));
  });

  test('a document type in use cannot be deleted', () async {
    await insertDocument(await insertVehicle());
    final type = (await documentTypes.getAllDocumentTypes()).first;

    await expectLater(documentTypes.deleteDocumentType(type.id!),
        throwsA(isA<DatabaseException>()));
  });

  test('deleting a vehicle type keeps its vehicles', () async {
    final type = (await vehicleTypes.getAllVehicleTypes()).first;
    final id = await vehicles.insertVehicle(Vehicle(
        name: 'Panda', licensePlate: 'AB123CD', vehicleTypeId: type.id));

    await vehicleTypes.deleteVehicleType(type.id!);

    expect((await vehicles.getVehicleById(id))!.vehicleTypeId, isNull);
  });

  test('the user can create more types without a code', () async {
    await vehicleTypes.insertVehicleType(VehicleType(name: 'Camper'));
    await vehicleTypes.insertVehicleType(VehicleType(name: 'Trattore'));

    expect(await vehicleTypes.getAllVehicleTypes(), hasLength(10));
  });
}
