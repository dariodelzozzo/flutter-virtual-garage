import "package:virtual_garage/database/database_service.dart";
import 'package:virtual_garage/domain/models/document.dart';


class DocumentRepository {
  final DatabaseService _databaseService = DatabaseService();
  static String tableName = Document.empty().tableName;

  Future<int> insertDocument(Document document) async {
    return await _databaseService.insert(tableName, document.toMap());
  }

  Future<List<Document>> getAllDocuments() async {
    List<Map<String, dynamic>> results = await _databaseService.getAll(tableName);
    return results.map((map) => Document.empty().fromMap(map)).toList();
  }

  Future<Document?> getDocumentById(int id) async {
    var result = await _databaseService.getById(tableName, id);
    return result != null ? Document.empty().fromMap(result) : null;
  }

  Future<int> updateDocument(Document document) async {
    return await _databaseService.update(tableName, document.toMap(), document.id!);
  }

  Future<int> deleteDocument(int id) async {
    return await _databaseService.delete(tableName, id);
  }
}
