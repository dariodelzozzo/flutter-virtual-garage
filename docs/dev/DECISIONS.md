# Design decisions

One line per decision, with the reason. Newest at the bottom.

## Scope
- Local-only app, no backend/login/sync — publish fast, data stays on the phone.
- Backup = manual ZIP export/import through the system file picker (the user
  saves it to iCloud / Google Drive) — simplest way to move to a new phone.
- Phase order: Vehicles → Documents → Deadlines+notifications → Maintenances →
  Attachments → Backup — reminders about due dates are the core of the app.

## Architecture
- State management: setState / FutureBuilder only — the user is learning Flutter.
- UI library: `material_ui` package instead of `flutter/material.dart` (Phase 0).
- `DatabaseService` singleton with generic CRUD; one repository per table.

## Database
- Versioned, forward-only migrations (`MigrationManager` + `mNNN_*.dart`),
  each in a transaction; a DB newer than the app is refused, untouched.
- No `createUser` / `writeUser` — single user app.
- `writeDate` is set on every update; inserts never replace existing rows.
- Foreign keys: vehicle type `SET NULL`, documents of a vehicle `CASCADE`,
  document type in use `RESTRICT`.
- Default types have a stable `code` (translated in UI); user types have none.
- Archiving via nullable `archivedAt` instead of deleting.
- Amounts in integer cents, parsed without `double` — no rounding errors.
- Due dates optional; due status computed from today, never stored
  (expiring soon = within 30 days); day difference computed in UTC.
- Multi-step writes go through `DatabaseService.transaction()` (all or
  nothing), e.g. renewal = insert new + archive old.
- Attachments (future): one explicit FK column per parent table, not a generic
  `res_model` / `res_id` pair.

## UI
- Only the vehicle name is required; license plate optional.
- Vehicle details page has two tabs: Details and Documents.
- Rare actions (archive, delete) in the three-dots menu; delete asks confirmation.
- Active documents sorted by due date, the ones without due date last.
- Renewal copies only type and name; due date proposed = old one + 1 year
  (Feb 29 → Feb 28), editable. An archived document cannot be renewed again.
- Archived documents live in a History page (row at the bottom of the
  Documents tab, only when not empty), shown without due-status colors.
- Languages: English (template) and Italian; the phone language is used.
