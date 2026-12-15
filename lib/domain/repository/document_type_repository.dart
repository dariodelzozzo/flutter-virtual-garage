import 'package:virtual_garage/database/database_service.dart';
import 'package:virtual_garage/domain/models/document_type.dart';

class DocumentTypeRepository {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertDocumentType(DocumentType documentType) async {
    return await _databaseService.insert(DocumentType.tableName, documentType.toMap());
  }

  Future<List<DocumentType>> getAllDocumentTypes() async {
    final results = await _databaseService.getAll(DocumentType.tableName);
    return results.map((map) => DocumentType.fromMap(map)).toList();
  }

  Future<DocumentType?> getDocumentTypeById(int id) async {
    final result = await _databaseService.getById(DocumentType.tableName, id);
    return result != null ? DocumentType.fromMap(result) : null;
  }

  Future<int> updateDocumentType(DocumentType documentType) async {
    documentType.writeDate = DateTime.now();
    return await _databaseService.update(DocumentType.tableName, documentType.toMap(), documentType.id!);
  }

  Future<int> deleteDocumentType(int id) async {
    return await _databaseService.delete(DocumentType.tableName, id);
  }
}
