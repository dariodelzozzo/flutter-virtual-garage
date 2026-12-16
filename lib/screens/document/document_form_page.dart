import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/amount.dart';
import 'package:virtual_garage/domain/models/document.dart';
import 'package:virtual_garage/domain/models/document_type.dart';
import 'package:virtual_garage/domain/repository/document_repository.dart';
import 'package:virtual_garage/domain/repository/document_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_type_label.dart';
import 'package:virtual_garage/widgets/date_field.dart';
import 'package:virtual_garage/widgets/form_helpers.dart';

/// Form to add a document to a vehicle.
/// Closes with `true` when the document is saved.
class DocumentFormPage extends StatefulWidget {
  const DocumentFormPage({super.key, required this.vehicleId});

  final int vehicleId;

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
  bool _saving = false;

  /// The last name filled in automatically from the type.
  String _suggestedName = '';

  @override
  void initState() {
    super.initState();
    _documentTypes = DocumentTypeRepository().getAllDocumentTypes();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _documentNumberController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _selectType(DocumentType type) {
    _documentTypeId = type.id;

    // Suggests the type as the name, without replacing what the user wrote.
    final label = documentTypeLabel(AppLocalizations.of(context), type);
    final name = _nameController.text;
    if (name.trim().isEmpty || name == _suggestedName) {
      _nameController.text = label;
      _suggestedName = label;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Disables the button, so a double tap cannot save the document twice.
    setState(() => _saving = true);

    final document = Document(
      vehicleId: widget.vehicleId,
      documentTypeId: _documentTypeId!,
      name: _nameController.text.trim(),
      documentNumber: textOrNull(_documentNumberController),
      issueDate: _issueDate,
      dueDate: _dueDate,
      amountCents: parseAmountCents(_amountController.text),
      notes: textOrNull(_notesController),
    );

    try {
      await DocumentRepository().insertDocument(document);
      if (!mounted) return;
      Navigator.pop(context, true);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).documentSaveError)),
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
        title: Text(l10n.documentNewTitle),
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
                  return DropdownButtonFormField<DocumentType>(
                    // Keeps long names inside the width of the field
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.documentType),
                    items: [
                      for (final type in types)
                        DropdownMenuItem(
                          value: type,
                          child: Text(documentTypeLabel(l10n, type)),
                        ),
                    ],
                    onChanged: (type) => _selectType(type!),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (type) =>
                        type == null ? l10n.fieldRequired : null,
                  );
                },
              ),
              gap,
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.documentName),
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
