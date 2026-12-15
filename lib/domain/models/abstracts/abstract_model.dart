/// Fields and conversions shared by all models.
abstract class Model {
  int? id;
  DateTime createDate;
  DateTime? writeDate;

  Model({
    this.id,
    DateTime? createDate,
    this.writeDate,
  }) : createDate = createDate ?? DateTime.now();

  /// Rebuilds the shared fields from a DB row.
  Model.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        createDate = DateTime.parse(map['createDate']),
        writeDate = parseDate(map['writeDate']);

  /// Converts the object to a DB row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'createDate': createDate.toIso8601String(),
      'writeDate': writeDate?.toIso8601String(),
    };
  }

  /// Reads an optional date from a DB column.
  static DateTime? parseDate(String? value) {
    return value != null ? DateTime.parse(value) : null;
  }

  /// Formats a calendar date as "2026-12-31", without time.
  /// In this format alphabetical order matches chronological order.
  static String? formatDay(DateTime? date) {
    return date?.toIso8601String().substring(0, 10);
  }
}
