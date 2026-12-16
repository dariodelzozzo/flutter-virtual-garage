import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';

/// An optional field left empty is saved as null.
String? textOrNull(TextEditingController controller) {
  final text = controller.text.trim();
  return text.isEmpty ? null : text;
}

/// Error message for a required field left empty, or null if it is filled in.
String? validateRequired(BuildContext context, String? value) {
  if (value == null || value.trim().isEmpty) {
    return AppLocalizations.of(context).fieldRequired;
  }
  return null;
}
