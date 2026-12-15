/// Abstract class that defines the structure of a model
abstract class Model {
  /// Common fields for all models
  int? id;
  DateTime? createDate;
  DateTime? writeDate;
  int? createUser;
  int? writeUser;

  /// Model database table name
  String get tableName;

  /// Create table statement
  String get createTableStatement {
    String columns = fields.entries.map((e) => "${e.key} ${e.value}").join(", ");
    return "CREATE TABLE IF NOT EXISTS $tableName ($columns)";
  }

  /// Define the database columns fields and types (column_name -> column_type)
  Map<String, String> get fields => {
    "id": "INTEGER PRIMARY KEY AUTOINCREMENT",
    "createDate": "TEXT DEFAULT CURRENT_TIMESTAMP",
    "writeDate": "TEXT",
    "createUser": "INTEGER",
    "writeUser": "INTEGER",
  };

  /// Convert the object to a map for the database
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "createDate": createDate?.toIso8601String(),
      "writeDate": writeDate?.toIso8601String(),
      "createUser": createUser,
      "writeUser": writeUser,
    };
  }

  /// Constructor that recreates the object from a map
  Model fromMap(Map<String, dynamic> map);
}