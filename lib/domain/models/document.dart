import 'package:virtual_garage/domain/models/abstracts/abstract_model.dart';

class Document extends Model{
  int? vehicleId;
  String name;
  String dueDate;

  Document(
    {
      int? id,
      this.vehicleId,
      required this.name,
      required this.dueDate,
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

  // Empty constructor
  Document.empty()
      : name = "Empty",
        dueDate = "2022-01-01" {
    this.id = null;
    this.createDate = DateTime.now();
    this.writeDate = null;
    this.createUser = null;
    this.writeUser = null;
    this.vehicleId = null;
  }

  @override
  String get tableName => 'documents';

  @override
  Map<String, String> get fields => {
    ...super.fields,
    "vehicleId": "INTEGER NOT NULL",
    "name": "TEXT NOT NULL",
    "dueDate": "TEXT NOT NULL",
  };

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      "vehicleId": vehicleId,
      "name": name,
      "dueDate": dueDate,
    };
  }

  @override
  Document fromMap(Map<String, dynamic> map) {
    return Document(
      id: map["id"],
      vehicleId: map["vehicleId"],
      name: map["name"],
      dueDate: map["dueDate"],
      createDate: map["createDate"] != null ? DateTime.parse(map["createDate"]) : null,
      writeDate: map["writeDate"] != null ? DateTime.parse(map["writeDate"]) : null,
      createUser: map["createUser"],
      writeUser: map["writeUser"],
    );
  }

}

