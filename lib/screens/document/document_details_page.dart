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
        );
      },
    );
  }

  Widget _detailsList(Document document, DocumentType? type) {
    final l10n = AppLocalizations.of(context);
    final (dueIcon, dueColor) = dueStyle(context, document.dueDate);
    final issueDate = document.issueDate;
    final amountCents = document.amountCents;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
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
          value: issueDate == null
              ? null
              : MaterialLocalizations.of(context).formatCompactDate(issueDate),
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
