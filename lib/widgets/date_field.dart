import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';

/// Form field for an optional date, chosen from the calendar.
///
/// It does not hold the date: the page passes [value] and gets the new one
/// from [onChanged], then rebuilds the field with setState().
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  Future<void> _pickDate(BuildContext context) async {
    // Otherwise the keyboard would open again after closing the calendar.
    FocusManager.instance.primaryFocus?.unfocus();

    final date = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    // The page may have been closed while we were waiting.
    if (date == null || !context.mounted) return;
    onChanged(date);
  }

  @override
  Widget build(BuildContext context) {
    final date = value;

    return InkWell(
      onTap: () => _pickDate(context),
      // Same look as a text field, but the text cannot be typed
      child: InputDecorator(
        isEmpty: date == null,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: date == null
              ? const Icon(Icons.calendar_today)
              : IconButton(
                  onPressed: () => onChanged(null),
                  tooltip: AppLocalizations.of(context).clearDate,
                  icon: const Icon(Icons.clear),
                ),
        ),
        child: Text(
          date == null
              ? ''
              : MaterialLocalizations.of(context).formatCompactDate(date),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
