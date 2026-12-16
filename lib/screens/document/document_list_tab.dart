import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/document_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_details_page.dart';
import 'package:virtual_garage/screens/document/document_form_page.dart';
import 'package:virtual_garage/screens/document/document_type_label.dart';
import 'package:virtual_garage/widgets/due_status_helpers.dart';

/// The documents of a vehicle, shown inside its details page.
class DocumentListTab extends StatefulWidget {
  const DocumentListTab({super.key, required this.vehicleId});

  final int vehicleId;

  @override
  State<DocumentListTab> createState() => _DocumentListTabState();
}

class _DocumentListTabState extends State<DocumentListTab> {
  // The documents, and their types by id.
  late Future<(List<Document>, Map<int, DocumentType>)> _data;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  Future<(List<Document>, Map<int, DocumentType>)> _loadData() async {
    final documents =
        await DocumentRepository().getActiveDocuments(widget.vehicleId);
    final types = await DocumentTypeRepository().getAllDocumentTypes();
    return (documents, {for (final type in types) type.id!: type});
  }

  Future<void> _openFormPage() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentFormPage(vehicleId: widget.vehicleId),
      ),
    );
    if (saved == true) _reload();
  }

  Future<void> _openDetailsPage(Document document) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentDetailsPage(documentId: document.id!),
      ),
    );
    // The document may have been edited or deleted from there.
    _reload();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _data = _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // A Scaffold inside the one of the page: this way the + button belongs to
    // this tab only.
    return Scaffold(
      body: FutureBuilder<(List<Document>, Map<int, DocumentType>)>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _message(l10n.documentsLoadError);
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (documents, types) = snapshot.data!;
          if (documents.isEmpty) {
            return _message(l10n.documentsEmpty);
          }
          return ListView.builder(
            // Extra space at the bottom, so the + button never covers a row
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              return _documentCard(document, types[document.documentTypeId]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openFormPage,
        tooltip: l10n.documentAdd,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _message(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _documentCard(Document document, DocumentType? type) {
    final l10n = AppLocalizations.of(context);
    final typeLabel = type == null ? null : documentTypeLabel(l10n, type);
    final (icon, color) = dueStyle(context, document.dueDate);

    return Card(
      // Keeps the touch effect inside the rounded corners
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () => _openDetailsPage(document),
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
