import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/amount.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/document_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_form_page.dart';
import 'package:virtual_garage/screens/document/document_type_label.dart';
import 'package:virtual_garage/widgets/confirm_delete.dart';
import 'package:virtual_garage/widgets/detail_row.dart';
import 'package:virtual_garage/widgets/due_status_helpers.dart';

class DocumentDetailsPage extends StatefulWidget {
  const DocumentDetailsPage({super.key, required this.documentId});

  final int documentId;

  @override
  State<DocumentDetailsPage> createState() => _DocumentDetailsPageState();
}

class _DocumentDetailsPageState extends State<DocumentDetailsPage> {
  late Future<(Document, DocumentType?)> _details;

  @override
  void initState() {
    super.initState();
    _details = _loadDetails();
  }

  Future<(Document, DocumentType?)> _loadDetails() async {
    final document =
        await DocumentRepository().getDocumentById(widget.documentId);
    if (document == null) {
      throw StateError('Document ${widget.documentId} not found');
    }
    final type = await DocumentTypeRepository()
        .getDocumentTypeById(document.documentTypeId);
    return (document, type);
  }

  Future<void> _openFormPage(Document document) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentFormPage(
          vehicleId: document.vehicleId,
          document: document,
        ),
      ),
    );
    if (saved != true || !mounted) return;

    setState(() {
      _details = _loadDetails();
    });
  }

  /// Opens the form for the document that replaces [document]. When it is
  /// saved, [document] is archived: this page goes back to the list, where
  /// the new document is shown.
  Future<void> _renew(Document document) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentFormPage(
          vehicleId: document.vehicleId,
          renewedDocument: document,
        ),
      ),
    );
    if (saved != true || !mounted) return;

    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(l10n.documentRenewed)));
  }

  Future<void> _delete(Document document) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await confirmDelete(
      context,
      name: document.name,
      message: l10n.documentDeleteMessage,
    );
    if (!confirmed) return;

    try {
      await DocumentRepository().deleteDocument(document.id!);
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(l10n.documentDeleted)));
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.documentDeleteError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return FutureBuilder<(Document, DocumentType?)>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.documentLoadError)),
          );
        }
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final (document, type) = snapshot.data!;
        return Scaffold(
          appBar: AppBar(
            title: Text(document.name),
            actions: [
              IconButton(
                onPressed: () => _openFormPage(document),
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit),
              ),
              IconButton(
                onPressed: () => _delete(document),
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: _detailsList(document, type),
          // An archived document has already been replaced.
          floatingActionButton: document.archivedAt != null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _renew(document),
                  icon: const Icon(Icons.autorenew),
                  label: Text(l10n.documentRenew),
                ),
        );
      },
    );
  }

  Widget _detailsList(Document document, DocumentType? type) {
    final l10n = AppLocalizations.of(context);
    final archivedAt = document.archivedAt;
    final (dueIcon, dueColor) =
        dueStyle(context, document.dueDate, archived: archivedAt != null);
    final issueDate = document.issueDate;
    final amountCents = document.amountCents;
    final dateFormat = MaterialLocalizations.of(context);

    return ListView(
      // Extra space at the bottom, so the Renew button never covers a row
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 88),
      children: [
        if (archivedAt != null)
          DetailRow(
            icon: Icons.archive_outlined,
            label: l10n.documentArchivedAt,
            value: dateFormat.formatCompactDate(archivedAt),
          ),
        DetailRow(
          icon: dueIcon,
          label: l10n.documentDueDate,
          value: dueText(context, document.dueDate),
          color: dueColor,
        ),
        DetailRow(
          icon: Icons.category,
          label: l10n.documentType,
          value: type == null ? null : documentTypeLabel(l10n, type),
        ),
        DetailRow(
          icon: Icons.calendar_today,
          label: l10n.documentIssueDate,
          value:
              issueDate == null ? null : dateFormat.formatCompactDate(issueDate),
        ),
        DetailRow(
          icon: Icons.pin,
          label: l10n.documentNumber,
          value: document.documentNumber,
        ),
        DetailRow(
          icon: Icons.payments_outlined,
          label: l10n.documentAmount,
          value: amountCents == null
              ? null
              : formatAmountCents(amountCents, l10n.localeName),
        ),
        DetailRow(
          icon: Icons.notes,
          label: l10n.documentNotes,
          value: document.notes,
        ),
      ],
    );
  }
}
