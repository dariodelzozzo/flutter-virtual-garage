# Status

Last update: 2026-12-18 · branch `mega_refactoring` · Phase 3.3 done, to be committed by the user

## Roadmap to the first release
- [x] Phase 0 — cleanup, material_ui → [phase-0](phases/phase-0.md)
- [x] Phase 1 — DB schema, migrations, repositories, tests → [phase-1](phases/phase-1.md)
- [x] Phase 2 — Vehicles: list, create, details, edit, archive, delete → [phase-2](phases/phase-2.md)
- [x] Phase 3 — Documents: list, create, details, edit, delete → [phase-3](phases/phase-3.md)
- [x] Phase 3.3 — Document renewal + history → [phase-3.3](phases/phase-3.3.md)
- [ ] Phase 4 — Deadlines overview + local notifications
- [ ] Phase 5 — Maintenances
- [ ] Phase 6 — Attachments (photos/PDF, one FK per parent table)
- [ ] Phase 7 — Backup: manual ZIP export/import via system file picker
- [ ] Release prep: icon, splash, store listing, privacy

## Next step
Phase 4 — deadlines overview + local notifications. Plan to be agreed with
the user (package for local notifications: to be confirmed).

## Open points
- No UI to manage vehicle/document types (only the defaults + DB support).
- Vehicle photo: placeholder `images/no_img.png` (real photos with attachments).

## Tests
40 tests, all green after Phase 3.3 (database, domain, migrations, widgets).
