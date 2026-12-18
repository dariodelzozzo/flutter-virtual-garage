import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/document_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_card.dart';
import 'package:virtual_garage/screens/document/document_details_page.dart';

/// The archived documents of a vehicle, for example the insurances of the
/// past years.
class DocumentHistoryPage extends StatefulWidget {
  const DocumentHistoryPage({super.key, required this.vehicleId});

  final int vehicleId;

  @override
  State<DocumentHistoryPage> createState() => _DocumentHistoryPageState();
}

class _DocumentHistoryPageState extends State<DocumentHistoryPage> {
  // The archived documents, and their types by id.
  late Future<(List<Document>, Map<int, DocumentType>)> _data;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  Future<(List<Document>, Map<int, DocumentType>)> _loadData() async {
    final documents =
        await DocumentRepository().getArchivedDocuments(widget.vehicleId);
    final types = await DocumentTypeRepository().getAllDocumentTypes();
    return (documents, {for (final type in types) type.id!: type});
  }

  Future<void> _openDetailsPage(Document document) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentDetailsPage(documentId: document.id!),
      ),
    );
    // The document may have been edited or deleted from there.
    if (!mounted) return;
    setState(() {
      _data = _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.documentHistory)),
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
            return _message(l10n.documentHistoryEmpty);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              return DocumentCard(
                document: document,
                type: types[document.documentTypeId],
                onTap: () => _openDetailsPage(document),
              );
            },
          );
        },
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
