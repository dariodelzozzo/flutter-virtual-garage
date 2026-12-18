# Status

Last update: 2026-12-18 · branch `mega_refactoring` · last commit `cafd89a`

## Roadmap to the first release
- [x] Phase 0 — cleanup, material_ui → [phase-0](phases/phase-0.md)
- [x] Phase 1 — DB schema, migrations, repositories, tests → [phase-1](phases/phase-1.md)
- [x] Phase 2 — Vehicles: list, create, details, edit, archive, delete → [phase-2](phases/phase-2.md)
- [x] Phase 3 — Documents: list, create, details, edit, delete → [phase-3](phases/phase-3.md)
- [ ] Phase 3.3 — Document renewal (archive the old one, prefill a new one)
- [ ] Phase 4 — Deadlines overview + local notifications
- [ ] Phase 5 — Maintenances
- [ ] Phase 6 — Attachments (photos/PDF, one FK per parent table)
- [ ] Phase 7 — Backup: manual ZIP export/import via system file picker
- [ ] Release prep: icon, splash, store listing, privacy

## Next step
Phase 3.3 — document renewal (closes Phase 3). Plan agreed with the user:
- A "Renew" button in `DocumentDetailsPage` opens `DocumentFormPage` with
  type and name prefilled. Proposed due date: one year after the old one,
  editable.
- On save the new document is inserted and the old one is archived
  (`archivedAt`). Both in one DB transaction: if one fails, neither happens.
  Note: `DatabaseService` has no transaction helper yet, it has to be added.
- At the bottom of the Documents tab, a "History" entry shows the archived
  documents of the vehicle.

## Open points
- `documents.archivedAt` exists but no UI uses it yet (meant for renewal).
- No UI to manage vehicle/document types (only the defaults + DB support).
- Vehicle photo: placeholder `images/no_img.png` (real photos with attachments).

## Tests
35 tests, all green at `cafd89a` (database, domain, migrations, widgets).
