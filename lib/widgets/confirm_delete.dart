import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';

/// Asks to confirm a deletion. Returns true only if the user taps on "Delete".
Future<bool> confirmDelete(
  BuildContext context, {
  required String name,
  required String message,
}) async {
  final l10n = AppLocalizations.of(context);

  // showDialog() works like a page: it completes with the value given to
  // pop(), or with null when the user taps outside the dialog.
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.deleteTitle(name)),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
