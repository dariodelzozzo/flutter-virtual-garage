import 'package:virtual_garage/domain/models/abstracts/abstract_model.dart';

class Document extends Model {
  static const tableName = 'documents';

  int vehicleId;
  int documentTypeId;
  String name;
  String? documentNumber;
  DateTime? issueDate;

  /// Null for the documents that never expire.
  DateTime? dueDate;

  /// Amount in cents (450.50 is saved as 45050), to avoid rounding errors.
  int? amountCents;
  String? notes;

  /// Set when the document is no longer current, for example after a renewal.
  DateTime? archivedAt;

  Document({
    super.id,
    required this.vehicleId,
    required this.documentTypeId,
    required this.name,
    this.documentNumber,
    this.issueDate,
    this.dueDate,
    this.amountCents,
    this.notes,
    this.archivedAt,
    super.createDate,
    super.writeDate,
  });

  Document.fromMap(Map<String, dynamic> map)
      : vehicleId = map['vehicleId'],
        documentTypeId = map['documentTypeId'],
        name = map['name'],
        documentNumber = map['documentNumber'],
        issueDate = Model.parseDate(map['issueDate']),
        dueDate = Model.parseDate(map['dueDate']),
        amountCents = map['amountCents'],
        notes = map['notes'],
        archivedAt = Model.parseDate(map['archivedAt']),
        super.fromMap(map);

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'vehicleId': vehicleId,
      'documentTypeId': documentTypeId,
      'name': name,
      'documentNumber': documentNumber,
      'issueDate': Model.formatDay(issueDate),
      'dueDate': Model.formatDay(dueDate),
      'amountCents': amountCents,
      'notes': notes,
      'archivedAt': archivedAt?.toIso8601String(),
    };
  }
}
