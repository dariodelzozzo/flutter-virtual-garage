import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/amount.dart';
import 'package:virtual_garage/domain/due_status.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/document_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_type_label.dart';
import 'package:virtual_garage/widgets/date_field.dart';
import 'package:virtual_garage/widgets/form_helpers.dart';

/// Form to add a document to a vehicle, to edit the given one or to renew it.
/// Closes with `true` when the document is saved.
class DocumentFormPage extends StatefulWidget {
  const DocumentFormPage({
    super.key,
    required this.vehicleId,
    this.document,
    this.renewedDocument,
  }) : assert(document == null || renewedDocument == null,
            'Edit or renew, not both');

  final int vehicleId;

  /// The document to edit, or null to add a new one.
  final Document? document;

  /// The document that the new one replaces. When set, the form starts from
  /// its type and name, and saving archives it.
  final Document? renewedDocument;

  @override
  State<DocumentFormPage> createState() => _DocumentFormPageState();
}

class _DocumentFormPageState extends State<DocumentFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _documentNumberController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  late final Future<List<DocumentType>> _documentTypes;
  int? _documentTypeId;
  DateTime? _dueDate;
  DateTime? _issueDate;
  bool _amountFilledIn = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _documentTypes = DocumentTypeRepository().getAllDocumentTypes();

    // When editing, start from the current data.
    final document = widget.document;
    if (document != null) {
      _nameController.text = document.name;
      _documentNumberController.text = document.documentNumber ?? '';
      _notesController.text = document.notes ?? '';
      _documentTypeId = document.documentTypeId;
      _dueDate = document.dueDate;
      _issueDate = document.issueDate;
    }

    // When renewing, only type and name stay the same: number, amount and
    // dates belong to the new document. The due date is proposed one year
    // after the old one, the user can change it.
    final renewed = widget.renewedDocument;
    if (renewed != null) {
      _nameController.text = renewed.name;
      _documentTypeId = renewed.documentTypeId;
      final oldDueDate = renewed.dueDate;
      _dueDate = oldDueDate == null ? null : oneYearAfter(oldDueDate);
    }
  }

  // The decimal separator depends on the language, which comes from the
  // context: it is not available yet in initState(), but it is here.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // This method can run again, for example if the language changes: fill in
    // the amount only once, or we would replace what the user is typing.
    if (_amountFilledIn) return;
    _amountFilledIn = true;

    final amountCents = widget.document?.amountCents;
    if (amountCents != null) {
      final localeName = AppLocalizations.of(context).localeName;
      _amountController.text = formatAmountCents(amountCents, localeName);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _documentNumberController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _selectType(List<DocumentType> types, int newTypeId) {
    final l10n = AppLocalizations.of(context);
    String? labelOf(int? typeId) {
      final type = types.where((type) => type.id == typeId).firstOrNull;
      return type == null ? null : documentTypeLabel(l10n, type);
    }

    // Suggests the type as the name, without replacing what the user wrote:
    // only an empty name or the one of the previous type is changed.
    final name = _nameController.text.trim();
    if (name.isEmpty || name == labelOf(_documentTypeId)) {
      _nameController.text = labelOf(newTypeId) ?? '';
    }
    _documentTypeId = newTypeId;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Disables the button, so a double tap cannot save the document twice.
    setState(() => _saving = true);

    final oldDocument = widget.document;
    final document = Document(
      // Not in the form: keep the values of the document we are editing.
      id: oldDocument?.id,
      createDate: oldDocument?.createDate,
      archivedAt: oldDocument?.archivedAt,
      vehicleId: widget.vehicleId,
      documentTypeId: _documentTypeId!,
      name: _nameController.text.trim(),
      documentNumber: textOrNull(_documentNumberController),
      issueDate: _issueDate,
      dueDate: _dueDate,
      amountCents: parseAmountCents(_amountController.text),
      notes: textOrNull(_notesController),
    );

    final renewed = widget.renewedDocument;
    try {
      if (renewed != null) {
        await DocumentRepository().renewDocument(renewed.id!, document);
      } else if (oldDocument == null) {
        await DocumentRepository().insertDocument(document);
      } else {
        await DocumentRepository().updateDocument(document);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).documentSaveError)),
      );
    }
  }

  /// The amount is optional but, if present, it must be a number.
  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (parseAmountCents(value) == null) {
      return AppLocalizations.of(context).amountInvalid;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.renewedDocument != null
              ? l10n.documentRenewTitle
              : widget.document == null
                  ? l10n.documentNewTitle
                  : l10n.documentEditTitle,
        ),
        leading: const CloseButton(),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              FutureBuilder<List<DocumentType>>(
                future: _documentTypes,
                builder: (context, snapshot) {
                  final types = snapshot.data ?? [];
                  return DropdownButtonFormField<int>(
                    // Keeps long names inside the width of the field
                    isExpanded: true,
                    initialValue: _documentTypeId,
                    decoration:
                        InputDecoration(labelText: '${l10n.documentType} *'),
                    items: [
                      for (final type in types)
                        DropdownMenuItem(
                          value: type.id,
                          child: Text(documentTypeLabel(l10n, type)),
                        ),
                    ],
                    onChanged: (id) => _selectType(types, id!),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (id) => id == null ? l10n.fieldRequired : null,
                  );
                },
              ),
              gap,
              TextFormField(
                controller: _nameController,
                decoration:
                    InputDecoration(labelText: '${l10n.documentName} *'),
                textCapitalization: TextCapitalization.sentences,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) => validateRequired(context, value),
              ),
              gap,
              DateField(
                label: l10n.documentDueDate,
                value: _dueDate,
                onChanged: (date) => setState(() => _dueDate = date),
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              ),
              gap,
              DateField(
                label: l10n.documentIssueDate,
                value: _issueDate,
                onChanged: (date) => setState(() => _issueDate = date),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              ),
              gap,
              TextFormField(
                controller: _documentNumberController,
                decoration: InputDecoration(labelText: l10n.documentNumber),
                autocorrect: false,
                textInputAction: TextInputAction.next,
              ),
              gap,
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: l10n.documentAmount),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: _validateAmount,
              ),
              gap,
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(labelText: l10n.documentNotes),
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
