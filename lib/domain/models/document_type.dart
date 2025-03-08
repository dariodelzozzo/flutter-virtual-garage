import 'package:virtual_garage/domain/models/abstracts/abstract_model.dart';

class DocumentType extends Model {
  String name;

  DocumentType(
    {
      int? id,
      required this.name,
      DateTime? createDate,
      DateTime? writeDate,
      int? createUser,
      int? writeUser,
    }
  ) {
    this.id = id;
    this.createDate = createDate ?? DateTime.now();
    this.writeDate = writeDate;
    this.createUser = createUser;
    this.writeUser = writeUser;
  }

  @override
  String get tableName => 'document_types';

  @override
  Map<String, String> get fields => {
    ...super.fields,
    "name": "TEXT NOT NULL",
  };

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      "name": name,
    };
  }

  @override
  DocumentType fromMap(Map<String, dynamic> map) {
    return DocumentType(
      id: map["id"],
      name: map["name"],
      createDate: map["createDate"] != null ? DateTime.parse(map["createDate"]) : null,
      writeDate: map["writeDate"] != null ? DateTime.parse(map["writeDate"]) : null,
      createUser: map["createUser"],
      writeUser: map["writeUser"],
    );
  }
}
