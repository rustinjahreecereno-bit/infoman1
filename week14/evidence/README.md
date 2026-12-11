# Week 14 Evidence Index

## SQL Evidence

- `database_setup.png` — Disposable database tables and seed counts
- `transaction_failure.png` — Successful commit and deliberate failure output
- `rollback_verification.png` — Verification that Tool 5 returned to its before-state
- `savepoint_result.png` — Savepoint rollback and final full rollback

## Application Evidence

Additional browser screenshots should show:

- Tool creation
- Tool editing
- Tool deletion confirmation and result
- Borrowing creation
- Tool return
- Active and returned borrowing states

## Automated Test Evidence

The application rollback test is:

`BorrowingTransactionRollbackTest`

Result:

`Tests run: 1, Failures: 0, Errors: 0, Skipped: 0`