import 'package:material_ui/material_ui.dart';

/// A row with a single detail. The ones not filled in show a dash.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final String? value;

  /// Color of the icon and of the value, or null for the default one.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label),
      subtitle: Text(value ?? '—', style: TextStyle(color: color)),
    );
  }
}
