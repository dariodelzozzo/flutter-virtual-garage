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
- Migrations use only SQL and fixed values, never model classes (models change,
  a migration must not). Foreign keys are off while migrating (recreating a
  table would trigger CASCADE) and checked with `foreign_key_check` at the end.
- `m001` is not released yet, so it may still change; after editing it, the
  app must be uninstalled from test devices (same version, old tables).
- Default types are inserted by the migration (no separate seeders): they must
  reach every user once. A new default type after release = a new migration.
- Type names are not unique, only `code` is: a migration adding a default type
  must not fail because the user already created one with that name.

## Future phases (agreed, not built yet)
- Deadlines screen (agreed 2026-12-18, replaces "grouped by urgency, type as
  a filter"): all vehicles, chronological; archived vehicles and documents
  excluded. Summary box on top ("N expired · M within 30 days"), then an
  "Expired" section, then the rest grouped by month; each row has a badge with
  the days left, colored by due status. No filter for now: category chips
  (All / Documents / Maintenances) come with Phase 5. Deadlines are derived
  from records, no `deadlines` table.
- Notifications: local only. On every change cancel all and reschedule the
  nearest ones (iOS keeps at most 64 pending), so no duplicates and no
  `reminders` table. Settings (days before, time) in preferences, not in SQLite,
  editable by the user in a Settings tab.
- Maintenances: own table + `maintenance_types` with stable codes, like
  documents; optional next due date.
- Attachments: one explicit FK column per parent table (vehicle, document,
  maintenance), not a generic `res_model` / `res_id` pair — SQLite keeps the
  links. Create the table after `maintenances` exists. Files in the app private
  folder, stored as relative paths (on iOS the absolute path changes after an
  update); deleting a record deletes rows by CASCADE but the app must delete
  the files. Vehicle cover photo = one of its attachments.
- Backup: ZIP with `manifest.json` (backup format, DB schema version, app
  version, date), the DB and the files. Close the DB before copying it. On
  restore: validate the archive, refuse a backup newer than the app, run the
  migrations on older ones, keep the current data until the restore succeeds,
  reschedule notifications. The app reminds how long ago the last backup was
  (a manual backup only helps if the user makes it).

## UI
- Only the vehicle name is required; license plate optional.
- Vehicle details page has two tabs: Details and Documents.
- Rare actions (archive, delete) in the three-dots menu; delete asks confirmation.
- Active documents sorted by due date, the ones without due date last.
- Renewal copies only type and name; due date proposed = old one + 1 year
  (Feb 29 → Feb 28), editable. An archived document cannot be renewed again.
- Archived documents live in a History page (row at the bottom of the
  Documents tab, only when not empty), shown without due-status colors.
- Bottom `NavigationBar`, introduced step by step: Garage + Deadlines (Phase
  4.1), Settings when it has content (notifications, later backup), Dashboard
  after the first release (it mostly repeats Garage and Deadlines). Visual
  reference: the user's ChatGPT prototype (Dashboard / Garage / Scadenze /
  Impostazioni); its graphic style is left to a polish step before release.
- Detail pages are pushed over the whole shell (the bar hides): one Navigator
  per tab would be much more complex. Switching tab rebuilds the page, so it
  reloads its data (scroll position is not kept).
- Languages: English (template) and Italian; the phone language is used.
