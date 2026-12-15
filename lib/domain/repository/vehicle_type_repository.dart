import 'package:virtual_garage/database/database_service.dart';
import 'package:virtual_garage/domain/models/vehicle_type.dart';

class VehicleTypeRepository {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertVehicleType(VehicleType vehicleType) async {
    return await _databaseService.insert(VehicleType.tableName, vehicleType.toMap());
  }

  Future<List<VehicleType>> getAllVehicleTypes() async {
    final results = await _databaseService.getAll(VehicleType.tableName);
    return results.map((map) => VehicleType.fromMap(map)).toList();
  }

  Future<VehicleType?> getVehicleTypeById(int id) async {
    final result = await _databaseService.getById(VehicleType.tableName, id);
    return result != null ? VehicleType.fromMap(result) : null;
  }

  Future<int> updateVehicleType(VehicleType vehicleType) async {
    vehicleType.writeDate = DateTime.now();
    return await _databaseService.update(VehicleType.tableName, vehicleType.toMap(), vehicleType.id!);
  }

  Future<int> deleteVehicleType(int id) async {
    return await _databaseService.delete(VehicleType.tableName, id);
  }
}
