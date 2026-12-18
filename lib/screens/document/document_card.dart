import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_type_label.dart';
import 'package:virtual_garage/widgets/due_status_helpers.dart';

/// A row of a document list: name, type and due date.
class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.document,
    required this.type,
    required this.onTap,
  });

  final Document document;
  final DocumentType? type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = this.type;
    final typeLabel = type == null ? null : documentTypeLabel(l10n, type);
    final (icon, color) = dueStyle(
      context,
      document.dueDate,
      archived: document.archivedAt != null,
    );

    return Card(
      // Keeps the touch effect inside the rounded corners
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color),
        title: Text(document.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Often the name is the same as the type: do not repeat it
            if (typeLabel != null && typeLabel != document.name)
              Text(typeLabel),
            Text(
              dueText(context, document.dueDate),
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
