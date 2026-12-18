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
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get archive => 'Archive';

  @override
  String get restore => 'Restore';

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
  String get vehiclesArchivedTitle => 'Archived Vehicles';

  @override
  String get vehiclesArchivedEmpty => 'No archived vehicles.';

  @override
  String get vehicleAdd => 'Add vehicle';

  @override
  String get vehicleLoadError => 'Could not load the vehicle.';

  @override
  String get vehicleUpdateError =>
      'Something went wrong. The vehicle was not changed.';

  @override
  String get vehicleArchivedAt => 'Archived on';

  @override
  String get vehicleArchived => 'Vehicle archived';

  @override
  String get vehicleRestored => 'Vehicle restored';

  @override
  String get vehicleDeleted => 'Vehicle deleted';

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get vehicleDeleteMessage =>
      'All its documents will be deleted too. This cannot be undone.\n\nTo keep the history, for example after a sale, archive it instead.';

  @override
  String get vehicleNewTitle => 'New Vehicle';

  @override
  String get vehicleEditTitle => 'Edit Vehicle';

  @override
  String get vehicleName => 'Name';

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

  @override
  String get vehicleTabDetails => 'Details';

  @override
  String get vehicleTabDocuments => 'Documents';

  @override
  String get documentsEmpty =>
      'No documents yet.\nTap + to add the first one, for example the insurance.';

  @override
  String get documentsLoadError => 'Could not load the documents.';

  @override
  String get documentAdd => 'Add document';

  @override
  String get documentNewTitle => 'New Document';

  @override
  String get documentEditTitle => 'Edit Document';

  @override
  String get documentLoadError => 'Could not load the document.';

  @override
  String get documentType => 'Type';

  @override
  String get documentName => 'Name';

  @override
  String get documentDueDate => 'Due date';

  @override
  String get documentIssueDate => 'Issue date';

  @override
  String get documentNumber => 'Document number';

  @override
  String get documentAmount => 'Amount';

  @override
  String get documentNotes => 'Notes';

  @override
  String get documentSaveError => 'Could not save the document.';

  @override
  String get documentDeleteMessage => 'This cannot be undone.';

  @override
  String get documentDeleted => 'Document deleted';

  @override
  String get documentDeleteError => 'Could not delete the document.';

  @override
  String get documentRenew => 'Renew';

  @override
  String get documentRenewTitle => 'Renew Document';

  @override
  String get documentRenewed =>
      'Document renewed. The old one is in the history.';

  @override
  String get documentArchivedAt => 'Archived on';

  @override
  String get documentHistory => 'History';

  @override
  String get documentHistoryEmpty => 'No archived documents.';

  @override
  String get amountInvalid => 'Invalid amount. Example: 450.50';

  @override
  String get dueNone => 'No due date';

  @override
  String dueValid(String date) {
    return 'Expires on $date';
  }

  @override
  String dueExpired(String date) {
    return 'Expired on $date';
  }

  @override
  String dueSoon(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days days',
      one: 'Expires tomorrow',
      zero: 'Expires today',
    );
    return '$_temp0 · $date';
  }

  @override
  String get documentTypeInsurance => 'Insurance';

  @override
  String get documentTypeRoadTax => 'Road tax';

  @override
  String get documentTypeInspection => 'Inspection';

  @override
  String get documentTypeRegistration => 'Registration certificate';

  @override
  String get documentTypeOther => 'Other';
}
