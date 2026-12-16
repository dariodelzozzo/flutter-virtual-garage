import 'package:virtual_garage/domain/models/vehicle_type.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';

/// Name of a vehicle type in the language of the phone.
String vehicleTypeLabel(AppLocalizations l10n, VehicleType type) {
  return switch (type.code) {
    'car' => l10n.vehicleTypeCar,
    'motorcycle' => l10n.vehicleTypeMotorcycle,
    'van' => l10n.vehicleTypeVan,
    'camper' => l10n.vehicleTypeCamper,
    'bicycle' => l10n.vehicleTypeBicycle,
    'kick_scooter' => l10n.vehicleTypeKickScooter,
    'boat' => l10n.vehicleTypeBoat,
    'other' => l10n.vehicleTypeOther,
    // Types created by the user have no code: show the name as it is.
    _ => type.name,
  };
}
