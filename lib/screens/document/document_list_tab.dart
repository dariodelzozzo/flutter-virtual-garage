import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/document_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_card.dart';
import 'package:virtual_garage/screens/document/document_details_page.dart';
import 'package:virtual_garage/screens/document/document_form_page.dart';
import 'package:virtual_garage/screens/document/document_history_page.dart';

/// What the tab shows: the active documents, their types by id, and how many
/// documents are in the history.
typedef _TabData = (List<Document>, Map<int, DocumentType>, int);

/// The documents of a vehicle, shown inside its details page.
class DocumentListTab extends StatefulWidget {
  const DocumentListTab({super.key, required this.vehicleId});

  final int vehicleId;

  @override
  State<DocumentListTab> createState() => _DocumentListTabState();
}

class _DocumentListTabState extends State<DocumentListTab> {
  late Future<_TabData> _data;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  Future<_TabData> _loadData() async {
    final repository = DocumentRepository();
    final documents = await repository.getActiveDocuments(widget.vehicleId);
    final archived = await repository.getArchivedDocuments(widget.vehicleId);
    final types = await DocumentTypeRepository().getAllDocumentTypes();
    return (
      documents,
      {for (final type in types) type.id!: type},
      archived.length,
    );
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
    // The document may have been edited, renewed or deleted from there.
    _reload();
  }

  Future<void> _openHistoryPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DocumentHistoryPage(vehicleId: widget.vehicleId),
      ),
    );
    // Archived documents may have been deleted from there.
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
      body: FutureBuilder<_TabData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _message(l10n.documentsLoadError);
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (documents, types, historyCount) = snapshot.data!;
          if (documents.isEmpty && historyCount == 0) {
            return _message(l10n.documentsEmpty);
          }
          return ListView(
            // Extra space at the bottom, so the + button never covers a row
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            children: [
              if (documents.isEmpty) _message(l10n.documentsEmpty),
              for (final document in documents)
                DocumentCard(
                  document: document,
                  type: types[document.documentTypeId],
                  onTap: () => _openDetailsPage(document),
                ),
              // Shown only when there is something in the history
              if (historyCount > 0)
                ListTile(
                  onTap: _openHistoryPage,
                  leading: const Icon(Icons.history),
                  title: Text(l10n.documentHistory),
                  trailing: Text('$historyCount'),
                ),
            ],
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
}
