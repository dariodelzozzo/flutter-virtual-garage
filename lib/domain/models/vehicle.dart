import 'package:virtual_garage/domain/models/abstracts/abstract_model.dart';

class Vehicle extends Model {
  static const tableName = 'vehicles';

  int? vehicleTypeId;
  String name;

  /// Null for the vehicles without a plate, such as bicycles and boats.
  String? licensePlate;
  String? brand;
  String? model;
  DateTime? registrationDate;
  String? notes;

  /// Set when the vehicle is no longer in use, for example after a sale.
  DateTime? archivedAt;

  Vehicle({
    super.id,
    this.vehicleTypeId,
    required this.name,
    this.licensePlate,
    this.brand,
    this.model,
    this.registrationDate,
    this.notes,
    this.archivedAt,
    super.createDate,
    super.writeDate,
  });

  Vehicle.fromMap(Map<String, dynamic> map)
      : vehicleTypeId = map['vehicleTypeId'],
        name = map['name'],
        licensePlate = map['licensePlate'],
        brand = map['brand'],
        model = map['model'],
        registrationDate = Model.parseDate(map['registrationDate']),
        notes = map['notes'],
        archivedAt = Model.parseDate(map['archivedAt']),
        super.fromMap(map);

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'vehicleTypeId': vehicleTypeId,
      'name': name,
      'licensePlate': licensePlate,
      'brand': brand,
      'model': model,
      'registrationDate': Model.formatDay(registrationDate),
      'notes': notes,
      'archivedAt': archivedAt?.toIso8601String(),
    };
  }
}
