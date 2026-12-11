# INFOMAN1 Week 18 Test Matrix

**Target release:** `finals`, ToolShare schema revision 1
**Environment:** Windows; Java `26.0.2.1`, Maven `3.9.16`, MySQL client/
`mysqldump` `26.7.0`; Docker and Node.js unavailable.
**Database source/restore target:** Not created or rehearsed in this workspace.

## Automated evidence actually executed

| Check | Command / evidence | Result |
|---|---|---|
| Compile/package | `mvn clean verify -DskipTests` | Exit 0; build SUCCESS; 72 main and 5 test sources compiled; tests skipped by command |
| Focused service tests | `mvn -Dtest=BusinessRuleServiceTest,BorrowingManagementServiceTest test` | Exit 0; 7 passed, 0 failed/errors/skipped |
| MySQL API/security/rollback tests | Full `mvn clean verify` on disposable MySQL test DB | Not run; no DB password env; status UNVERIFIED |
| MySQL DDL, seed, views, grants | Import all release files on disposable DB | Authored, not executed |
| SQL savepoint | `release/transaction_demo.sql` | Authored, not executed |
| Backup/restore | Separate target procedure in [`setup.md`](setup.md) | Not performed |
| Browser/application acceptance | Packaged startup and browser/API checks | Not performed; no Node.js |

`mvnw.cmd` failed to launch in this workspace; direct Maven 3.9.16 was used.
The `BorrowingTransactionRollbackTest` was updated to use the Week 18 fixture
IDs 1801–1803 but has not been run against the DB.

## Required final acceptance matrix

Fill `Observed result`, `Evidence path`, and date with actual runs. Do not erase
failed attempts; add a retest row.

| ID | Scenario and expected result | Observed result | Evidence |
|---|---|---|---|
| A1 | Manager creates Tool, reads it back, reloads app; row persists | Pending | Pending |
| A2 | Manager updates Tool; fields and joined inventory view reflect change | Pending | Pending |
| A3 | Delete unreferenced Tool succeeds; referenced Tool is denied by FK/policy | Pending | Pending |
| A4 | Create active Borrowing makes Tool unavailable; return closes it and restores availability | Pending | Pending |
| A5 | Active Borrowing edit/delete denied; returned record update/delete allowed | Pending | Pending |
| A6 | Invalid dates and duplicate/conflicting operations rejected | Pending | Pending |
| A7 | Views return expected joined rows; base-data change appears in next query | Pending | Pending |
| A8 | Application success transaction changes borrowing + tool consistently | Pending | Pending |
| A9 | Forced post-write failure leaves no partial app DB changes | Pending | Pending |
| A10 | SQL savepoint: partial rollback removes only insert; full rollback restores both seed state values | Pending | Pending |
| A11 | Runtime identity can perform required app work but cannot run DDL/admin action | Pending | Pending |
| A12 | Report identity reads views but its test write is denied | Pending | Pending |
| A13 | Revoke/restore privilege operation verified after reconnect | Pending | Pending |
| A14 | Backup imported to distinct restore target; counts, selected rows, views, constraints match | Pending | Pending |
| A15 | App configured only to restore target starts and completes smoke flow | Pending | Pending |

## Restore evidence worksheet

- Source DB name and schema revision: pending (`toolshare_week18`, rev. 1)
- Dump timestamp/client/server versions and command: pending
- DDL freeze window and export inspection result: pending
- Restore target name: pending (`toolshare_week18_restore`)
- Table counts / selected row comparisons / view checks: pending
- Target identity `CURRENT_USER()` and `SHOW GRANTS`: pending
- Report write-denial output: pending
- App target-only startup and smoke result: pending
- Redaction/assessor access check: pending

No positive result is claimed for a scenario until a dated artifact is stored
in [`evidence/`](evidence/).
