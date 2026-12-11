# INFOMAN1 Week 14 Checkpoint

## Project Information

- Project: ToolShare
- Course: INFOMAN1
- Infoman repository: `C:\Users\RUSTIN JAHREE CERENO\OneDrive\Documents\infoman1`
- Application repository: `C:\Users\RUSTIN JAHREE CERENO\OneDrive\Documents\webdev2`
- Application branch: `week14`
- Application link: https://github.com/rustinjahreecereno-bit/webdev2/tree/week14
- Database engine: MySQL with InnoDB

## Week 13 Continuation

The Week 13 database design is documented in:

- `week13/lecture.md`
- `week13/checkpoint.md`
- `week13/schema.sql`
- `week13/seed.sql`
- `week13/views.sql`
- `week13/evidence/`

Week 14 continues the same ToolShare domain. The application was not copied into this repository.

## Principal Resources

### Tools

The application supports:

- Create
- List
- Detail read
- Update
- Delete

Tool records contain an ID, name, category, purchase date, storage location, and availability.

### Borrowings

The application supports:

- Create borrowing
- List borrowing records
- Detail read
- Return borrowing

A borrowing connects a member and a tool.

## CRUD and Validation Evidence

Browser tests verified:

- Tool creation
- Tool editing
- Tool deletion
- Delete confirmation
- Borrowing creation
- Tool return

API tests verified:

- `200 OK` for reads
- `201 Created` for borrowing creation
- `400 Bad Request` for missing fields
- `404 Not Found` for an invalid member
- `409 Conflict` for an unavailable tool
- `409 Conflict` for an already-returned borrowing
- `204 No Content` for tool deletion

The browser refreshes inventory and borrowing data after successful operations.

## Affected-Row Handling

The service checks tool availability before creating a borrowing and checks for an existing active borrowing.

The SQL scenarios inspect `ROW_COUNT()` after the conditional tool update. A successful update must affect one row. A zero-row result means the expected availability state was not present.

## Delete Policy

A tool cannot be deleted when referenced by:

- Borrowing records
- Tool certification requirements

The application returns `409 Conflict` instead of deleting historical data or disabling foreign-key checks.

## Business Invariant

A tool marked unavailable must have exactly one active borrowing record, and a tool marked available must not have an active borrowing record.

An active borrowing has `return_date IS NULL`.

## Application Transaction Evidence

Test class:

`BorrowingTransactionRollbackTest`

Verified result:

`Tests run: 1, Failures: 0, Errors: 0, Skipped: 0`

The test deliberately fails after both related changes are attempted. The tool remains available and no active borrowing remains from the failed transaction.

## SQL Transaction Evidence

The executable scenarios are in:

`week14/transactions.sql`

The scenarios were executed against the disposable database:

`toolshare_infoman_week14_test`

The database was created from the Week 14 backup and completed with the Week 14 migrations for:

- `tool.is_available`
- `borrowing.borrow_id AUTO_INCREMENT`

### Successful Commit

The successful workflow:

1. Locked Tool 8.
2. Changed Tool 8 availability from `1` to `0`.
3. Inserted borrowing ID `10`.
4. Committed both changes.

The verification query showed Tool 8 unavailable with an active borrowing record.

### Controlled Failure and Full Rollback

The failure workflow:

1. Locked Tool 5.
2. Changed Tool 5 availability.
3. Inserted a borrowing record.
4. Triggered a deliberate SQL error.
5. The transaction ended without committing.

Verification showed:

- Tool 5 availability: `1`
- Active borrowings for Tool 5: `0`

This confirms that no partial change remained.

### Savepoint Rollback

The savepoint workflow used Tool 4.

Results:

- The first mutation changed Tool 4 availability from `1` to `0`.
- A borrowing row was inserted after the savepoint.
- `ROLLBACK TO SAVEPOINT` removed the borrowing row.
- Tool 4 remained unavailable inside the transaction.
- The final `ROLLBACK` restored Tool 4 to available.
- Final active borrowings for Tool 4: `0`

Evidence is stored in:

`week14/evidence/savepoint_result.png`

The SQL scenarios demonstrate both partial rollback to a savepoint and full transaction rollback.

## Concurrency Control

The application uses pessimistic write locks through Spring Data JPA with `SELECT ... FOR UPDATE`.

The tool row is locked before availability is checked and changed. This prevents concurrent requests from borrowing the same last available tool.

The transaction is short and does not wait for user input.

## Deliverables

- `week14/lecture.md`
- `week14/transactions.sql`
- `week14/checkpoint.md`
- `week14/evidence/`

The application implementation remains in the connected WEBDEV2 repository.