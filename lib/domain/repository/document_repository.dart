import 'package:virtual_garage/database/database_service.dart';
import 'package:virtual_garage/domain/models/document.dart';

class DocumentRepository {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertDocument(Document document) async {
    return await _databaseService.insert(Document.tableName, document.toMap());
  }

  Future<List<Document>> getAllDocuments() async {
    final results = await _databaseService.getAll(Document.tableName);
    return results.map((map) => Document.fromMap(map)).toList();
  }

  /// The current documents of a vehicle. The first ones to expire come first,
  /// the ones without a due date come last.
  Future<List<Document>> getActiveDocuments(int vehicleId) async {
    final results = await _databaseService.getAll(
      Document.tableName,
      where: 'vehicleId = ? AND archivedAt IS NULL',
      whereArgs: [vehicleId],
      orderBy: 'dueDate IS NULL, dueDate, name',
    );
    return results.map((map) => Document.fromMap(map)).toList();
  }

  Future<Document?> getDocumentById(int id) async {
    final result = await _databaseService.getById(Document.tableName, id);
    return result != null ? Document.fromMap(result) : null;
  }

  Future<int> updateDocument(Document document) async {
    document.writeDate = DateTime.now();
    return await _databaseService.update(Document.tableName, document.toMap(), document.id!);
  }

  Future<int> deleteDocument(int id) async {
    return await _databaseService.delete(Document.tableName, id);
  }
}
