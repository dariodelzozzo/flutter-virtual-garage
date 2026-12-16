// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Garage Virtuale';

  @override
  String get save => 'Salva';

  @override
  String get edit => 'Modifica';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get archive => 'Archivia';

  @override
  String get restore => 'Ripristina';

  @override
  String get fieldRequired => 'Campo obbligatorio';

  @override
  String get clearDate => 'Cancella data';

  @override
  String get vehiclesTitle => 'I tuoi veicoli';

  @override
  String get vehiclesEmpty =>
      'Non ci sono ancora veicoli.\nTocca + per aggiungere il primo.';

  @override
  String get vehiclesLoadError => 'Impossibile caricare i veicoli.';

  @override
  String get vehiclesArchivedTitle => 'Veicoli archiviati';

  @override
  String get vehiclesArchivedEmpty => 'Non ci sono veicoli archiviati.';

  @override
  String get vehicleAdd => 'Aggiungi veicolo';

  @override
  String get vehicleLoadError => 'Impossibile caricare il veicolo.';

  @override
  String get vehicleUpdateError =>
      'Qualcosa è andato storto. Il veicolo non è stato modificato.';

  @override
  String get vehicleArchivedAt => 'Archiviato il';

  @override
  String get vehicleArchived => 'Veicolo archiviato';

  @override
  String get vehicleRestored => 'Veicolo ripristinato';

  @override
  String get vehicleDeleted => 'Veicolo eliminato';

  @override
  String vehicleDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get vehicleDeleteMessage =>
      'Verranno eliminati anche tutti i suoi documenti. L\'operazione non si può annullare.\n\nPer conservare lo storico, per esempio dopo una vendita, archivialo.';

  @override
  String get vehicleNewTitle => 'Nuovo veicolo';

  @override
  String get vehicleEditTitle => 'Modifica veicolo';

  @override
  String get vehicleName => 'Nome *';

  @override
  String get vehicleNameHint => 'Per esempio: Auto di famiglia';

  @override
  String get vehicleLicensePlate => 'Targa';

  @override
  String get vehicleType => 'Tipo';

  @override
  String get vehicleBrand => 'Marca';

  @override
  String get vehicleModel => 'Modello';

  @override
  String get vehicleRegistrationDate => 'Data di immatricolazione';

  @override
  String get vehicleNotes => 'Note';

  @override
  String get vehicleSaveError => 'Impossibile salvare il veicolo.';

  @override
  String get vehicleTypeCar => 'Auto';

  @override
  String get vehicleTypeMotorcycle => 'Moto';

  @override
  String get vehicleTypeVan => 'Furgone';

  @override
  String get vehicleTypeCamper => 'Camper';

  @override
  String get vehicleTypeBicycle => 'Bicicletta';

  @override
  String get vehicleTypeKickScooter => 'Monopattino';

  @override
  String get vehicleTypeBoat => 'Barca';

  @override
  String get vehicleTypeOther => 'Altro';
}
