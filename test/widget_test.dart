import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:virtual_garage/database/database_service.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/main.dart';
import 'package:virtual_garage/widgets/date_field.dart';

void main() {
  late Directory tempDir;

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

  /// Starts the app on a phone-sized screen (the default one is 800x600).
  Future<void> startApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const VirtualGarage());
  }

  /// Widget tests run on a fake clock, where the real DB never answers.
  /// runAsync() lets real time pass until [finder] finds something.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsOneWidget);
  }

  Finder field(String label) => find.ancestor(
      of: find.text(label), matching: find.byType(TextFormField));

  Finder dateField(String label) => find.ancestor(
      of: find.text(label), matching: find.byType(DateField));

  testWidgets('an empty garage invites to add a vehicle', (tester) async {
    await startApp(tester);
    expect(find.text('Your Vehicles'), findsOneWidget);

    await waitFor(tester, find.textContaining('No vehicles yet'));
  });

  testWidgets('the app follows the language of the phone', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await startApp(tester);
    expect(find.text('I tuoi veicoli'), findsOneWidget);

    await waitFor(tester, find.textContaining('Non ci sono ancora veicoli'));
  });

  testWidgets('only the name is required', (tester) async {
    await startApp(tester);
    await waitFor(tester, find.textContaining('No vehicles yet'));
    await tester.tap(find.byTooltip('Add vehicle'));
    await waitFor(tester, find.text('New Vehicle'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Required field'), findsOneWidget);

    // The error disappears as soon as the field is filled in.
    await tester.enterText(field('Name *'), 'Bicycle');
    await tester.pump();
    expect(find.text('Required field'), findsNothing);

    await tester.tap(find.text('Save'));
    await waitFor(tester, find.text('Your Vehicles'));
    await waitFor(tester, find.text('Bicycle'));
    await tester.pumpAndSettle();

    final vehicle = (await tester
            .runAsync(() => VehicleRepository().getAllVehicles()))!
        .single;
    expect(vehicle.licensePlate, isNull);
  });

  testWidgets('a new vehicle is saved and shown in the list', (tester) async {
    await startApp(tester);
    await waitFor(tester, find.textContaining('No vehicles yet'));
    await tester.tap(find.byTooltip('Add vehicle'));
    await waitFor(tester, find.text('New Vehicle'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Name *'), ' Panda ');
    await tester.enterText(field('License plate'), 'ab123cd');
    await tester.enterText(field('Brand'), 'Fiat');

    // The types come from the DB: wait until the field can be opened.
    await tester.tap(find.text('Type'));
    await waitFor(tester, find.text('Motorcycle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Motorcycle'));
    await tester.pumpAndSettle();

    await tester.tap(dateField('Registration date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await waitFor(tester, find.text('Panda'));
    await tester.pumpAndSettle();
    expect(find.text('AB123CD'), findsOneWidget);

    final vehicle = (await tester
            .runAsync(() => VehicleRepository().getAllVehicles()))!
        .single;
    final now = DateTime.now();
    expect(vehicle.name, 'Panda');
    expect(vehicle.brand, 'Fiat');
    expect(vehicle.model, isNull);
    expect(vehicle.vehicleTypeId, 2);
    expect(vehicle.registrationDate, DateTime(now.year, now.month, now.day));
  });

  testWidgets('a vehicle can be opened and edited', (tester) async {
    final createDate = DateTime(2026, 1, 2, 3, 4);
    final archivedAt = DateTime(2026, 5, 6, 7, 8);
    await tester.runAsync(() => VehicleRepository().insertVehicle(Vehicle(
          vehicleTypeId: 2,
          name: 'Vespa',
          licensePlate: 'AB12345',
          brand: 'Piaggio',
          registrationDate: DateTime(2015, 3, 8),
          notes: 'Blue',
          createDate: createDate,
          archivedAt: archivedAt,
        )));
    await startApp(tester);

    // The vehicle is archived: open the list of the archived ones.
    await waitFor(tester, find.textContaining('No vehicles yet'));
    await tester.tap(find.byTooltip('Archived Vehicles'));
    await tester.pump();

    // The details show the data of the vehicle.
    await waitFor(tester, find.text('Vespa'));
    await tester.tap(find.text('Vespa'));
    await waitFor(tester, find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Motorcycle'), findsOneWidget);
    expect(find.text('AB12345'), findsOneWidget);
    expect(find.text('3/8/2015'), findsOneWidget);

    // The form starts from the current data.
    await tester.tap(find.byTooltip('Edit'));
    await waitFor(tester, find.text('Edit Vehicle'));
    await tester.pumpAndSettle();
    await waitFor(tester, find.text('Motorcycle'));
    expect(find.text('3/8/2015'), findsOneWidget);
    await tester.enterText(field('Name *'), 'Vespa 125');
    await tester.enterText(field('Notes'), '');
    await tester.tap(find.text('Save'));

    // Both the details and the list show the new name.
    await waitFor(tester, find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await waitFor(tester, find.text('Vespa 125'));
    expect(find.text('Blue'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Archived Vehicles'), findsOneWidget);
    await waitFor(tester, find.text('Vespa 125'));

    final vehicle = (await tester
            .runAsync(() => VehicleRepository().getAllVehicles()))!
        .single;
    expect(vehicle.name, 'Vespa 125');
    expect(vehicle.notes, isNull);
    expect(vehicle.vehicleTypeId, 2);
    expect(vehicle.licensePlate, 'AB12345');
    expect(vehicle.registrationDate, DateTime(2015, 3, 8));
    expect(vehicle.writeDate, isNotNull);
    expect(vehicle.createDate, createDate);
    expect(vehicle.archivedAt, archivedAt);
  });

  /// Opens the details of the only vehicle in the list, then its menu.
  Future<void> openMenu(WidgetTester tester, String vehicleName) async {
    await waitFor(tester, find.text(vehicleName));
    await tester.pumpAndSettle();
    await tester.tap(find.text(vehicleName));
    await waitFor(tester, find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
  }

  testWidgets('a vehicle can be archived and restored', (tester) async {
    await tester.runAsync(
        () => VehicleRepository().insertVehicle(Vehicle(name: 'Panda')));
    await startApp(tester);

    await openMenu(tester, 'Panda');
    await tester.tap(find.text('Archive'));
    await waitFor(tester, find.textContaining('No vehicles yet'));
    await tester.pumpAndSettle();
    expect(find.text('Vehicle archived'), findsOneWidget);

    await tester.tap(find.byTooltip('Archived Vehicles'));
    await tester.pump();
    await openMenu(tester, 'Panda');
    expect(find.text('Archived on'), findsOneWidget);
    await tester.tap(find.text('Restore'));
    await waitFor(tester, find.text('No archived vehicles.'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Your Vehicles'), findsOneWidget);
    await waitFor(tester, find.text('Panda'));
  });

  testWidgets('a vehicle is deleted only after confirming', (tester) async {
    await tester.runAsync(
        () => VehicleRepository().insertVehicle(Vehicle(name: 'Panda')));
    await startApp(tester);

    await openMenu(tester, 'Panda');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Panda?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
        await tester.runAsync(() => VehicleRepository().getAllVehicles()),
        hasLength(1));

    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await waitFor(tester, find.textContaining('No vehicles yet'));
    await tester.pumpAndSettle();
    expect(find.text('Vehicle deleted'), findsOneWidget);
    expect(await tester.runAsync(() => VehicleRepository().getAllVehicles()),
        isEmpty);
  });

  testWidgets('a document can be added to a vehicle', (tester) async {
    await tester.runAsync(
        () => VehicleRepository().insertVehicle(Vehicle(name: 'Panda')));
    await startApp(tester);
    await waitFor(tester, find.text('Panda'));
    await tester.tap(find.text('Panda'));
    await waitFor(tester, find.text('Documents'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documents'));
    await waitFor(tester, find.textContaining('No documents yet'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add document'));
    await waitFor(tester, find.text('New Document'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Required field'), findsNWidgets(2));

    // Choosing the type also fills in the name.
    await tester.tap(find.text('Type *'));
    await waitFor(tester, find.text('Insurance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insurance'));
    await tester.pumpAndSettle();
    expect(find.text('Required field'), findsNothing);

    // The calendar opens on today.
    await tester.tap(dateField('Due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Amount'), 'abc');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.textContaining('Invalid amount'), findsOneWidget);
    await tester.enterText(field('Amount'), '450,5');
    await tester.tap(find.text('Save'));

    await waitFor(tester, find.textContaining('Expires today'));
    await tester.pumpAndSettle();
    expect(find.text('Insurance'), findsOneWidget);

    final document = (await tester
            .runAsync(() => DocumentRepository().getAllDocuments()))!
        .single;
    expect(document.name, 'Insurance');
    expect(document.amountCents, 45050);
    expect(document.issueDate, isNull);
  });

  testWidgets('a document can be opened, edited and deleted', (tester) async {
    final createDate = DateTime(2026, 1, 2, 3, 4);
    await tester.runAsync(() async {
      final vehicleId =
          await VehicleRepository().insertVehicle(Vehicle(name: 'Panda'));
      await DocumentRepository().insertDocument(Document(
        vehicleId: vehicleId,
        documentTypeId: 1,
        name: 'Insurance',
        documentNumber: 'POL-1',
        issueDate: DateTime(2020, 3, 8),
        dueDate: DateTime(2021, 3, 8),
        amountCents: 45050,
        notes: 'Full cover',
        createDate: createDate,
      ));
    });
    await startApp(tester);
    await waitFor(tester, find.text('Panda'));
    await tester.tap(find.text('Panda'));
    await waitFor(tester, find.text('Documents'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documents'));
    await waitFor(tester, find.text('Insurance'));
    await tester.pumpAndSettle();

    // Details
    await tester.tap(find.text('Insurance'));
    await waitFor(tester, find.text('POL-1'));
    await tester.pumpAndSettle();
    expect(find.text('Expired on 3/8/2021'), findsOneWidget);
    expect(find.text('3/8/2020'), findsOneWidget);
    expect(find.text('450.50'), findsOneWidget);

    // Edit: the name follows the type, because the user had not changed it.
    await tester.tap(find.byTooltip('Edit'));
    await waitFor(tester, find.text('Edit Document'));
    await tester.pumpAndSettle();
    expect(find.text('450.50'), findsOneWidget);
    await tester.tap(find.text('Type *'));
    await waitFor(tester, find.text('Road tax'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Road tax'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Notes'), '');
    await tester.tap(find.text('Save'));
    await waitFor(tester, find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await waitFor(tester, find.widgetWithText(AppBar, 'Road tax'));

    final document = (await tester
            .runAsync(() => DocumentRepository().getAllDocuments()))!
        .single;
    expect(document.name, 'Road tax');
    expect(document.documentTypeId, 2);
    expect(document.notes, isNull);
    expect(document.documentNumber, 'POL-1');
    expect(document.amountCents, 45050);
    expect(document.issueDate, DateTime(2020, 3, 8));
    expect(document.dueDate, DateTime(2021, 3, 8));
    expect(document.createDate, createDate);
    expect(document.writeDate, isNotNull);

    // Delete
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Road tax?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await waitFor(tester, find.textContaining('No documents yet'));
    await tester.pumpAndSettle();
    expect(find.text('Document deleted'), findsOneWidget);
    expect(await tester.runAsync(() => DocumentRepository().getAllDocuments()),
        isEmpty);
  });

  testWidgets('a document can be renewed and found in the history',
      (tester) async {
    await tester.runAsync(() async {
      final vehicleId =
          await VehicleRepository().insertVehicle(Vehicle(name: 'Panda'));
      await DocumentRepository().insertDocument(Document(
        vehicleId: vehicleId,
        documentTypeId: 1,
        name: 'Insurance',
        documentNumber: 'POL-1',
        dueDate: DateTime(2021, 3, 8),
        amountCents: 45050,
      ));
    });
    await startApp(tester);
    await waitFor(tester, find.text('Panda'));
    await tester.tap(find.text('Panda'));
    await waitFor(tester, find.text('Documents'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documents'));
    await waitFor(tester, find.text('Insurance'));
    await tester.pumpAndSettle();
    // Nothing archived yet: no history.
    expect(find.text('History'), findsNothing);

    await tester.tap(find.text('Insurance'));
    await waitFor(tester, find.text('POL-1'));
    await tester.pumpAndSettle();

    // The form starts from type and name, with the due date one year later.
    await tester.tap(find.text('Renew'));
    await waitFor(tester, find.text('Renew Document'));
    await tester.pumpAndSettle();
    // Both the type and the name.
    expect(find.text('Insurance'), findsNWidgets(2));
    expect(find.text('3/8/2022'), findsOneWidget);
    expect(find.text('POL-1'), findsNothing);
    expect(find.text('450.50'), findsNothing);
    await tester.enterText(field('Document number'), 'POL-2');
    await tester.tap(find.text('Save'));

    // Back to the list, with the new document only.
    await waitFor(tester, find.text('History'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Document renewed'), findsOneWidget);
    expect(find.text('Expired on 3/8/2022'), findsOneWidget);
    expect(find.text('Expired on 3/8/2021'), findsNothing);

    // The old document is in the history, and cannot be renewed again.
    await tester.tap(find.text('History'));
    await waitFor(tester, find.text('Expired on 3/8/2021'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insurance'));
    await waitFor(tester, find.text('POL-1'));
    await tester.pumpAndSettle();
    expect(find.text('Archived on'), findsOneWidget);
    expect(find.text('Renew'), findsNothing);

    final all = (await tester
        .runAsync(() => DocumentRepository().getAllDocuments()))!;
    final renewed = all.singleWhere((d) => d.archivedAt == null);
    expect(renewed.documentNumber, 'POL-2');
    expect(renewed.dueDate, DateTime(2022, 3, 8));
    expect(all.singleWhere((d) => d.archivedAt != null).documentNumber,
        'POL-1');
  });
}
