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

  /// The archived documents of a vehicle, for example the old insurances.
  /// The most recent come first.
  Future<List<Document>> getArchivedDocuments(int vehicleId) async {
    final results = await _databaseService.getAll(
      Document.tableName,
      where: 'vehicleId = ? AND archivedAt IS NOT NULL',
      whereArgs: [vehicleId],
      orderBy: 'dueDate IS NULL, dueDate DESC, archivedAt DESC',
    );
    return results.map((map) => Document.fromMap(map)).toList();
  }

  /// Saves [newDocument] and archives the document [oldDocumentId] that it
  /// replaces. Both or neither: if one step fails, nothing is changed.
  /// Fails if the old document does not exist or is already archived, so the
  /// same document cannot be renewed twice. Returns the id of the new one.
  Future<int> renewDocument(int oldDocumentId, Document newDocument) {
    return _databaseService.transaction((txn) async {
      final newId = await txn.insert(Document.tableName, newDocument.toMap());

      final now = DateTime.now().toIso8601String();
      final archived = await txn.update(
        Document.tableName,
        {'archivedAt': now, 'writeDate': now},
        where: 'id = ? AND archivedAt IS NULL',
        whereArgs: [oldDocumentId],
      );
      // Throwing here undoes the insert above too.
      if (archived != 1) {
        throw Exception(
            'Document $oldDocumentId does not exist or is already archived');
      }
      return newId;
    });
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
