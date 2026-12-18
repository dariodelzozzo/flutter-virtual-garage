# Phase 3.3 — Document renewal and history

Commit: to be filled in (the user commits) · Date: 2026-12-18

## Goal
Renew a document (archive the old one, start the new one from it) and show
the archived documents of a vehicle. Closes Phase 3.

## Done
- `DatabaseService.transaction()`: runs a function in a sqflite transaction
  (all or nothing). Inside it use only `txn`, never the service (deadlock).
- `DocumentRepository.renewDocument(oldId, newDocument)`: inserts the new one
  and archives the old one in one transaction; fails (nothing changed) if the
  old one is missing or already archived. `getArchivedDocuments(vehicleId)`.
- `oneYearAfter()` in `due_status.dart`: proposed due date; Feb 29 → Feb 28.
- "Renew" FAB in `DocumentDetailsPage` (not for archived documents): opens
  `DocumentFormPage(renewedDocument: ...)` with type + name prefilled, due date
  = old one + 1 year (empty if the old one had none). After saving, back to
  the list with a SnackBar.
- `DocumentHistoryPage` (archived documents), reached from a "History" row at
  the bottom of `DocumentListTab`, shown only when there is something in it.
- Archived documents: "Archived on" row in details, neutral icon/color
  (`dueStyle(..., archived: true)`), still editable and deletable.
- `DocumentCard` extracted, shared by the list tab and the history page.
- Tests: 40, all green (renewal, rollback, history order, oneYearAfter,
  widget test of the whole renewal flow).

## Files
- New: `lib/screens/document/document_card.dart`, `document_history_page.dart`
- Changed: `database_service.dart`, `document_repository.dart`,
  `due_status.dart`, `due_status_helpers.dart`, document details/form/list
  tab, `app_en.arb` / `app_it.arb`, `database_test.dart`, `domain_test.dart`,
  `widget_test.dart`

## Decisions
- Renewal copies only type and name: number, amount, dates and notes belong
  to the new document.
- History sorted by due date, most recent first (no due date last).
- After a renewal the details page closes: the old document is archived and
  the list shows the new one.

## Left open
- In tests the SnackBar briefly shows on every Scaffold during the page
  transition (nested Scaffolds): check only after `pumpAndSettle()`.
