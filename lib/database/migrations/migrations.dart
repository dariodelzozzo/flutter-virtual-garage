import 'package:virtual_garage/database/migrations/m001_initial_schema.dart';
import 'package:virtual_garage/database/migrations/migration.dart';

/// All the migrations, from the oldest to the newest.
///
/// The position in the list is the database version (the first one is 1), so
/// only add new migrations at the end: never reorder or remove them.
const List<Migration> migrations = [
  M001InitialSchema(),
];
