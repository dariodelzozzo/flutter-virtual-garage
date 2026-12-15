import 'package:virtual_garage/database/database_service.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';

class VehicleRepository {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertVehicle(Vehicle vehicle) async {
    return await _databaseService.insert(Vehicle.tableName, vehicle.toMap());
  }

  Future<List<Vehicle>> getAllVehicles() async {
    final results = await _databaseService.getAll(Vehicle.tableName);
    return results.map((map) => Vehicle.fromMap(map)).toList();
  }

  Future<Vehicle?> getVehicleById(int id) async {
    final result = await _databaseService.getById(Vehicle.tableName, id);
    return result != null ? Vehicle.fromMap(result) : null;
  }

  Future<int> updateVehicle(Vehicle vehicle) async {
    vehicle.writeDate = DateTime.now();
    return await _databaseService.update(Vehicle.tableName, vehicle.toMap(), vehicle.id!);
  }

  Future<int> deleteVehicle(int id) async {
    return await _databaseService.delete(Vehicle.tableName, id);
  }
}
