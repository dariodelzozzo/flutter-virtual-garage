# Status

Last update: 2026-12-18 · branch `mega_refactoring` · Phase 3 done (last commit `731421d`)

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
- [ ] Release prep: icon, splash, store listing, privacy, plus:
  - Android release signing (now the debug keys, refused by Google Play).
  - App name shown on the phone: still `virtual_garage` (Android label,
    iOS `CFBundleName`).
  - Application ID `com.ddzsoftware.virtual_garage` (iOS
    `com.ddzsoftware.virtualGarage`): cannot change after publishing, confirm.
  - Google Play: new personal accounts may need a closed test with 12
    testers for 14 days before publishing (to be confirmed, start early).
  - First test on iOS: never run there yet.

## Next step
Phase 4.1 — navigation bar + Deadlines page (plan agreed 2026-12-18, see the
"Deadlines screen" and "NavigationBar" lines in DECISIONS.md):
- Shell page with a bottom `NavigationBar`: Garage (current `VehicleListPage`)
  and Deadlines. Selected index in `setState`; detail pages pushed on top.
- Deadlines page: active documents with a due date of active vehicles; summary
  box, "Expired" section, then grouped by month, days-left badge; tap opens
  `DocumentDetailsPage`. No filter yet. No new packages.

Then Phase 4.2 — local notifications + Settings tab (days before, time).
Waiting for the user: research on the packages (notifications, time zone,
preferences storage); when to ask the notification permission (proposed: when
the first document with a due date is saved).

## Open points
- First release scope, to be decided: proposed Vehicles + Documents +
  Deadlines/notifications + Backup, with Maintenances and Attachments in a
  later update. The roadmap above still lists them all before release prep.
- Default types, to be decided before publishing (m001 can still change):
  keep them in production or not; "Bollo" and "Revisione" are Italian only.
- Renaming a default type must clear its `code`, or the translated label would
  hide the new name (needed with the types management UI).
- Maintenances due by km (e.g. service every 15,000 km), not only by date:
  to be discussed in Phase 5.
- No UI to manage vehicle/document types (only the defaults + DB support).
- Vehicle photo: placeholder `images/no_img.png` (real photos with attachments).

## Tests
40 tests, all green after Phase 3.3 (database, domain, migrations, widgets).
