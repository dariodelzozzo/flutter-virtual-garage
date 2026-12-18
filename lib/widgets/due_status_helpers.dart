import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/due_status.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';

/// Icon and color for a due date. The color is null when there is nothing to
/// highlight.
///
/// Always show [dueText] too: color alone is not enough for those who cannot
/// tell the colors apart.
///
/// An [archived] document has already been replaced: its due date needs no
/// attention, even when it has passed.
(IconData, Color?) dueStyle(
  BuildContext context,
  DateTime? dueDate, {
  bool archived = false,
}) {
  if (archived) return (Icons.history, null);
  return switch (dueStatusOf(dueDate)) {
    DueStatus.expired => (Icons.error, Theme.of(context).colorScheme.error),
    DueStatus.expiringSoon => (Icons.warning_amber, Colors.orange.shade900),
    DueStatus.valid || DueStatus.none => (Icons.description_outlined, null),
  };
}

/// Describes a due date, for example "Expires in 15 days · 12/31/2026".
String dueText(BuildContext context, DateTime? dueDate) {
  final l10n = AppLocalizations.of(context);
  if (dueDate == null) return l10n.dueNone;

  final date = MaterialLocalizations.of(context).formatCompactDate(dueDate);
  return switch (dueStatusOf(dueDate)) {
    DueStatus.expired => l10n.dueExpired(date),
    DueStatus.expiringSoon => l10n.dueSoon(daysUntil(dueDate), date),
    DueStatus.valid || DueStatus.none => l10n.dueValid(date),
  };
}
