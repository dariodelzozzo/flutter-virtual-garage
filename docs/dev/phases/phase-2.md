# Phase 2 — Vehicles

Commits: 2.1 `1021782` · 2.2 `cb10415` · 2.3 `21c5bce`

## Done
- 2.1 `VehicleListPage` reads from DB (empty and error states);
  `VehicleFormPage` creates vehicles (only name required). Italian + English
  texts set up (`l10n.yaml`, `lib/l10n/*.arb`). Widget tests.
- 2.2 `VehicleDetailsPage` (FutureBuilder, `DetailRow`), edit via the same form.
- 2.3 Archive / restore (`archivedAt`), archived list
  (`VehicleListPage(archived: true)`), delete with confirmation
  (`confirmDelete`), which also deletes its documents (CASCADE).

## Patterns to reuse
- `Navigator.push<bool>` returns `true` when the form saved → caller reloads.
- `_reload()` checks `mounted` then reassigns the Future inside `setState`.
- Type names shown with `vehicleTypeLabel(l10n, type)`.

## Files
- `lib/screens/vehicle/` (list, form, details, type label)
- `lib/widgets/detail_row.dart`, `confirm_delete.dart`, `form_helpers.dart`
