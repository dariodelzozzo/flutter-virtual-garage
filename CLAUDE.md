# Virtual Garage — context for Claude

Flutter app to manage vehicles, their documents and due dates, with reminders.
Local-only (SQLite via sqflite): no backend, login or sync. Goal: first release
on the stores soon, with manual backup/restore to move data to a new phone.

## Start of every session
1. Read `docs/dev/STATUS.md` (where we are, next step). It is short: read it first.
2. Read `docs/dev/DECISIONS.md` only if the task touches architecture or DB.
3. Read a `docs/dev/phases/*.md` file only if the task builds on that phase.
Do not explore the whole codebase when these files already answer the question.

## Context management
- Never load the whole `docs/` folder: read only what the current task needs.
- Search for specific symbols, files and references (grep) before opening
  files; read only the relevant part of large files.
- Show only excerpts of command output and logs (e.g. `tail`, the failing
  test), not the full text, unless the full text is needed.
- Do not guess: when something in the docs or the code cannot be verified,
  write "To be confirmed" and ask the user instead of inventing it.

## End of every step (when the user confirms it is done / before committing)
- Create `docs/dev/phases/phase-X.Y.md` from `docs/dev/phases/_TEMPLATE.md`.
- Update `docs/dev/STATUS.md` (done list, next step, open points).
- Add to `docs/dev/DECISIONS.md` any new design choice, with its reason.
Keep these files short: they exist to save tokens.

## Working with the user
- The user is learning Flutter: chat in Italian, explain the Flutter concepts
  behind changes, keep state management simple (setState / FutureBuilder,
  no Provider/Riverpod/Bloc), no extra packages unless needed.
- Code comments, TODOs, commit messages and these docs: in English.
- Favour what the first release needs; push back on speculative features.
- Commits: "Phase X.Y: short description", one commit per step.

## Code conventions
- UI imports `package:material_ui/material_ui.dart` (not `flutter/material.dart`).
- Layers: `lib/database/` (DatabaseService singleton, MigrationManager,
  migrations) → `lib/domain/` (models, repositories, pure logic) →
  `lib/screens/<feature>/` (pages) + `lib/widgets/` (shared widgets/helpers).
- Schema changes: add a new forward-only migration `mNNN_*.dart` and register
  it in `migrations.dart`. Never edit an already released migration.
- Dates: stored as ISO text; calendar days via `Model.formatDay` ("2026-12-31").
- Money: integer cents (`amountCents`), see `lib/domain/amount.dart`.
- Due status is computed, never stored (`lib/domain/due_status.dart`).
- Default types have a stable `code`, translated in `*_type_label.dart`;
  user-created types have no code.
- Texts: `lib/l10n/app_en.arb` (template) + `app_it.arb`, then `flutter gen-l10n`
  (also runs on `flutter pub get` / build).

## Trying the app
- The user's emulator (Pixel 3a) holds their own test data: never uninstall the
  app or change its data there without asking.
- To try changes use a separate emulator started read-only (e.g.
  `emulator -avd Pixel_Fold_API_35 -port 5580 -no-window -read-only`): nothing
  is kept when it stops. Stop it when done.

## Commands
- `flutter test` — DB tests use `sqflite_common_ffi` with a temp DB path.
- `flutter analyze`
