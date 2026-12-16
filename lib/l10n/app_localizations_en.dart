// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Virtual Garage';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get fieldRequired => 'Required field';

  @override
  String get clearDate => 'Clear date';

  @override
  String get vehiclesTitle => 'Your Vehicles';

  @override
  String get vehiclesEmpty => 'No vehicles yet.\nTap + to add the first one.';

  @override
  String get vehiclesLoadError => 'Could not load the vehicles.';

  @override
  String get vehicleAdd => 'Add vehicle';

  @override
  String get vehicleLoadError => 'Could not load the vehicle.';

  @override
  String get vehicleNewTitle => 'New Vehicle';

  @override
  String get vehicleEditTitle => 'Edit Vehicle';

  @override
  String get vehicleName => 'Name *';

  @override
  String get vehicleNameHint => 'For example: Family car';

  @override
  String get vehicleLicensePlate => 'License plate';

  @override
  String get vehicleType => 'Type';

  @override
  String get vehicleBrand => 'Brand';

  @override
  String get vehicleModel => 'Model';

  @override
  String get vehicleRegistrationDate => 'Registration date';

  @override
  String get vehicleNotes => 'Notes';

  @override
  String get vehicleSaveError => 'Could not save the vehicle.';

  @override
  String get vehicleTypeCar => 'Car';

  @override
  String get vehicleTypeMotorcycle => 'Motorcycle';

  @override
  String get vehicleTypeVan => 'Van';

  @override
  String get vehicleTypeCamper => 'Motorhome';

  @override
  String get vehicleTypeBicycle => 'Bicycle';

  @override
  String get vehicleTypeKickScooter => 'Kick scooter';

  @override
  String get vehicleTypeBoat => 'Boat';

  @override
  String get vehicleTypeOther => 'Other';
}
