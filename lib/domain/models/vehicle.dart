import 'package:virtual_garage/domain/models/abstracts/abstract_model.dart';

class Vehicle extends Model {
  String name;
  String licensePlate;
  String? photoUri;

  Vehicle(
    {
      int? id,
      required this.name,
      required this.licensePlate,
      this.photoUri,
      DateTime? createDate,
      DateTime? writeDate,
      int? createUser,
      int? writeUser
    }
  ) {
    this.id = id;
    this.createDate = createDate ?? DateTime.now();
    this.writeDate = writeDate;
    this.createUser = createUser;
    this.writeUser = writeUser;
  }

  // Empty constructor
  Vehicle.empty()
      : name = "Empty",
        licensePlate = "12TEST34" {
    this.id = null;
    this.createDate = DateTime.now();
    this.writeDate = null;
    this.createUser = null;
    this.writeUser = null;
    this.photoUri = null;
  }

  @override
  String get tableName => 'vehicles';

  @override
  Map<String, String> get fields => {
    ...super.fields,
    "name": "TEXT NOT NULL",
    "licensePlate": "TEXT NOT NULL",
    "photoUri": "TEXT NOT NULL",
  };

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      "name": name,
      "licensePlate": licensePlate,
      "photoUri": photoUri,
    };
  }

  @override
  Vehicle fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map["id"],
      name: map["name"],
      licensePlate: map["licensePlate"],
      photoUri: map["photoUri"],
      createDate: map["createDate"] != null ? DateTime.parse(map["createDate"]) : null,
      writeDate: map["writeDate"] != null ? DateTime.parse(map["writeDate"]) : null,
      createUser: map["createUser"],
      writeUser: map["writeUser"],
    );
  }

}
