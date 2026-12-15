import 'package:virtual_garage/domain/models/abstracts/abstract_model.dart';

class VehicleType extends Model {
  static const tableName = 'vehicle_types';

  /// Stable identifier of a default type, used to translate its name.
  /// Null for the types created by the user.
  String? code;
  String name;

  VehicleType({
    super.id,
    this.code,
    required this.name,
    super.createDate,
    super.writeDate,
  });

  VehicleType.fromMap(Map<String, dynamic> map)
      : code = map['code'],
        name = map['name'],
        super.fromMap(map);

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'code': code,
      'name': name,
    };
  }
}
