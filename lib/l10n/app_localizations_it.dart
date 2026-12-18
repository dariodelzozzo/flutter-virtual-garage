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
  String deleteTitle(String name) {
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
  String get vehicleName => 'Nome';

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

  @override
  String get vehicleTabDetails => 'Dati';

  @override
  String get vehicleTabDocuments => 'Documenti';

  @override
  String get documentsEmpty =>
      'Non ci sono ancora documenti.\nTocca + per aggiungere il primo, per esempio l\'assicurazione.';

  @override
  String get documentsLoadError => 'Impossibile caricare i documenti.';

  @override
  String get documentAdd => 'Aggiungi documento';

  @override
  String get documentNewTitle => 'Nuovo documento';

  @override
  String get documentEditTitle => 'Modifica documento';

  @override
  String get documentLoadError => 'Impossibile caricare il documento.';

  @override
  String get documentType => 'Tipo';

  @override
  String get documentName => 'Nome';

  @override
  String get documentDueDate => 'Scadenza';

  @override
  String get documentIssueDate => 'Data di emissione';

  @override
  String get documentNumber => 'Numero documento';

  @override
  String get documentAmount => 'Importo';

  @override
  String get documentNotes => 'Note';

  @override
  String get documentSaveError => 'Impossibile salvare il documento.';

  @override
  String get documentDeleteMessage => 'L\'operazione non si può annullare.';

  @override
  String get documentDeleted => 'Documento eliminato';

  @override
  String get documentDeleteError => 'Impossibile eliminare il documento.';

  @override
  String get documentRenew => 'Rinnova';

  @override
  String get documentRenewTitle => 'Rinnova documento';

  @override
  String get documentRenewed =>
      'Documento rinnovato. Il vecchio è nello storico.';

  @override
  String get documentArchivedAt => 'Archiviato il';

  @override
  String get documentHistory => 'Storico';

  @override
  String get documentHistoryEmpty => 'Nessun documento archiviato.';

  @override
  String get amountInvalid => 'Importo non valido. Esempio: 450,50';

  @override
  String get dueNone => 'Senza scadenza';

  @override
  String dueValid(String date) {
    return 'Scade il $date';
  }

  @override
  String dueExpired(String date) {
    return 'Scaduto il $date';
  }

  @override
  String dueSoon(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Scade tra $days giorni',
      one: 'Scade domani',
      zero: 'Scade oggi',
    );
    return '$_temp0 · $date';
  }

  @override
  String get documentTypeInsurance => 'Assicurazione';

  @override
  String get documentTypeRoadTax => 'Bollo';

  @override
  String get documentTypeInspection => 'Revisione';

  @override
  String get documentTypeRegistration => 'Libretto';

  @override
  String get documentTypeOther => 'Altro';
}
