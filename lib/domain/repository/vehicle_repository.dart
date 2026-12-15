import "package:virtual_garage/database/database_service.dart";
import 'package:virtual_garage/domain/models/vehicle.dart';


class VehicleRepository {
  final DatabaseService _databaseService = DatabaseService();
  static String tableName = Vehicle.empty().tableName;

  Future<int> insertVehicle(Vehicle vehicle) async {
    return await _databaseService.insert(tableName, vehicle.toMap());
  }

  Future<List<Vehicle>> getAllVehicles() async {
    List<Map<String, dynamic>> results = await _databaseService.getAll(tableName);
    return results.map((map) => Vehicle.empty().fromMap(map)).toList();
  }

  Future<Vehicle?> getVehicleById(int id) async {
    var result = await _databaseService.getById(tableName, id);
    return result != null ? Vehicle.empty().fromMap(result) : null;
  }

  Future<int> updateVehicle(Vehicle vehicle) async {
    return await _databaseService.update(tableName, vehicle.toMap(), vehicle.id!);
  }

  Future<int> deleteVehicle(int id) async {
    return await _databaseService.delete(tableName, id);
  }
}
