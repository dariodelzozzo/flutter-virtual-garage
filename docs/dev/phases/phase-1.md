# Phase 1 — Database schema, migrations, repositories

Commit: `47da814`

## Goal
A real, versioned schema for vehicles and documents, covered by tests.

## Done
- `MigrationManager` + `Migration` base class; `M001InitialSchema`.
- Tables: `vehicle_types`, `document_types`, `vehicles`, `documents`
  (all with `id`, `createDate`, `writeDate`).
  - vehicles: `vehicleTypeId`, `name`*, `licensePlate`, `brand`, `model`,
    `registrationDate`, `notes`, `archivedAt`.
  - documents: `vehicleId`*, `documentTypeId`*, `name`*, `documentNumber`,
    `issueDate`, `dueDate`, `amountCents`, `notes`, `archivedAt`.
- Default types with stable codes: vehicles car, motorcycle, van, camper,
  bicycle, kick_scooter, boat, other; documents insurance, road_tax,
  inspection, registration, other.
- Models use `fromMap()` constructors; shared fields in `abstract_model.dart`.
- Repositories for vehicles, documents and both type tables.
- Tests with `sqflite_common_ffi`: `database_test.dart`, `migration_manager_test.dart`.

## Files
- `lib/database/` (service, migration manager, migrations/)
- `lib/domain/models/`, `lib/domain/repository/`
