import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';

/// Name of a document type in the language of the phone.
String documentTypeLabel(AppLocalizations l10n, DocumentType type) {
  return switch (type.code) {
    'insurance' => l10n.documentTypeInsurance,
    'road_tax' => l10n.documentTypeRoadTax,
    'inspection' => l10n.documentTypeInspection,
    'registration' => l10n.documentTypeRegistration,
    'other' => l10n.documentTypeOther,
    // Types created by the user have no code: show the name as it is.
    _ => type.name,
  };
}
