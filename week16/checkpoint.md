# INFOMAN1 Week 16 Checkpoint

## Project Information

- Project: ToolShare
- Course: INFOMAN1
- Repository: `https://github.com/rustinjahreecereno-bit/infoman1`
- Application repository: `https://github.com/rustinjahreecereno-bit/webdev2/tree/week16`
- Database engine: MySQL 26.7
- Disposable test database: `toolshare_week16_test`
- Runtime application account: `toolshare_app`

## Week 16 Deliverables

- `week16/lecture.md`
- `week16/test_matrix.md`
- `week16/verification.sql`
- `week16/defects.md`
- `week16/checkpoint.md`
- `week16/evidence/`

## Feature-Complete Checklist

| Requirement | Status | Evidence |
|---|---|---|
| Application CRUD remains functional | Complete | WEBDEV2 Week 16 browser evidence |
| Tool detail and reporting views | Complete | `verification.sql` and application evidence |
| Required-field validation | Complete | `verification.sql` |
| Date-range validation | Complete | `verification.sql` |
| Duplicate unique-value validation | Complete | `verification.sql` |
| Invalid foreign-key rejection | Complete | `verification.sql` |
| Successful multi-record transaction | Complete | WEBDEV2 transaction test |
| Failed post-write rollback | Complete | WEBDEV2 rollback test |
| Runtime privilege denial | Complete | INFOMAN1 Week 15 access-control evidence |
| Report privilege denial | Complete | INFOMAN1 Week 15 access-control evidence |
| Report aggregate verification | Complete | `verification.sql` |
| Query-plan inspection | Complete | `verification.sql` |
| Defect documentation | Complete | `defects.md` |

## Automated Application Result

```text
Tests run: 12
Failures: 0
Errors: 0
Skipped: 0
The application tests covered service rules, API/security behavior, successful MySQL commit, failed MySQL rollback, and application context startup.
Database Verification
The verification script uses the disposable database:
toolshare_week16_test
It must not be run against the normal runtime database.

The script verifies:
- Database identity
- Starting row counts
- Inventory view results
- Category aggregates
- Missing-record behavior
- Required-field constraints
- Date-range constraints
- Unique-value conflicts
- Invalid foreign keys
- Successful atomic commit
- Full rollback after related writes
- EXPLAIN output for an important borrowing query
Reporting Result
The inventory report is based on vw_tool_inventory.

The category aggregate uses a LEFT JOIN and COUNT(tool_id) so categories with zero available tools remain visible with a count of zero.
Remaining Limitations
- The disposable database contains a small fictional dataset.
- Browser acceptance tests are manual.
- SQL verification must be repeated if the disposable database is recreated.
- The query-plan result is diagnostic and not a large-scale performance benchmark.
Final Status
The ToolShare Week 16 database verification deliverables are complete and connected to the WEBDEV2 Week 16 application branch.

Create `week16\defects.md`:

```cmd
notepad week16\defects.md
# INFOMAN1 Week 16 Defects and Retests

## Defect 1: Disposable Database Schema Drift

### Symptom

The earlier disposable database backup did not contain all columns and identity behavior required by the Week 14 and Week 16 application.

Examples included:

- Missing `is_available` column.
- `borrow_id` not configured for automatic generation.

### Root Cause

The backup was created from an earlier database version before the borrowing workflow changes were applied.

### Repair

The disposable test database was recreated from the current ToolShare database structure and imported into:

```text
toolshare_week16_test
The verification script uses the current application-compatible schema.
Retest
The Spring Boot application connected successfully to the disposable database, and the MySQL transaction tests passed.
Tests run: 12
Failures: 0
Errors: 0
Skipped: 0
Status: FIXED
Defect 2: Test Context Lacked Isolated Database Configuration
Symptom
The initial Maven test run failed with:
Unable to determine Dialect without JDBC metadata
Root Cause
The test context did not have an isolated datasource URL and temporary database password configured.
Repair
- Added a dedicated test profile.
- Added src/test/resources/application-test.properties.
- Created toolshare_week16_test.
- Supplied DB_TEST_PASSWORD only during test execution.
- Kept the normal runtime database separate.
Retest
The complete automated suite passed without failures or errors.

Status: FIXED
Tested Risk 1: Incorrect Report Aggregation
Risk
A LEFT JOIN report using COUNT(*) could count a category with no matching available tools as one row.
Verification
The report uses:
COUNT(t.tool_id)
and places the availability condition in the ON clause.
Result
Categories with zero available tools remain visible with a count of zero.

Status: VERIFIED
Tested Risk 2: Invalid Relationship Data
Risk
An invalid member or tool reference could create an orphan borrowing record.
Verification
The verification script attempts an invalid foreign-key insert in the disposable MySQL database.
Result
MySQL rejects the insert and the transaction is rolled back.

Status: VERIFIED
Regression Summary
The following existing behavior remained functional:
- Tool CRUD
- Borrowing creation and return
- Authentication and authorization
- Restricted runtime database access
- Read-only report access
- Transaction commit
- Transaction rollback
- Delete protection for referenced tools