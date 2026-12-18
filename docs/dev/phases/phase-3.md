# Phase 3 — Documents

Commits: 3.1 `b5450a2` · 3.2 `cafd89a`

## Done
- 3.1 Documents tab in `VehicleDetailsPage` (`DocumentListTab`), sorted by due
  date (no due date last); `DocumentFormPage` to create documents.
  `DateField` widget (date picker), amount parsing in cents
  (`lib/domain/amount.dart`), due status (`lib/domain/due_status.dart`:
  none / expired / expiringSoon ≤30 days / valid).
- 3.2 `DocumentDetailsPage`, edit via the same form, delete with confirmation.
  `dueText()` / status helpers in `lib/widgets/due_status_helpers.dart`.

## Files
- `lib/screens/document/` (list tab, form, details, type label)
- `lib/widgets/date_field.dart`, `due_status_helpers.dart`
- Tests: `domain_test.dart` (due status, amounts), widget tests for documents.

## Left open
- Renewal (planned as Phase 3.3): `documents.archivedAt` is ready but unused.
