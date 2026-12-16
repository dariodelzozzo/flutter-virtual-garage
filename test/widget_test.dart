import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:virtual_garage/database/database_service.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/main.dart';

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

  testWidgets('an empty garage invites to add a vehicle', (tester) async {
    await tester.pumpWidget(const VirtualGarage());
    expect(find.text('Your Vehicles'), findsOneWidget);

    await waitFor(tester, find.textContaining('No vehicles yet'));
  });

  testWidgets('the app follows the language of the phone', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(const VirtualGarage());
    expect(find.text('I tuoi veicoli'), findsOneWidget);

    await waitFor(tester, find.textContaining('Non ci sono ancora veicoli'));
  });

  testWidgets('only the name is required', (tester) async {
    await tester.pumpWidget(const VirtualGarage());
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
    await tester.pumpWidget(const VirtualGarage());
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

    await tester.tap(field('Registration date'));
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
}
