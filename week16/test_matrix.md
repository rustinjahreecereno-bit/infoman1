# INFOMAN1 Week 16 Test Matrix

| ID | Requirement | Preconditions | Input or Action | Expected Result | Actual Result | Status | Evidence |
|---|---|---|---|---|---|---|---|
| INF-01 | Valid create | Manager session; available storage location | Create a temporary tool | Tool is created and appears in inventory | Tool ID 14 was created | PASS | WEBDEV2 `03_manager_create.png` |
| INF-02 | List and detail read | Authenticated reader session | Load inventory and open tool detail | Records and full detail are displayed | Inventory and tool detail loaded | PASS | `01_inventory_list.png`, `02_tool_detail.png` |
| INF-03 | Valid update | Temporary tool exists | Change the tool name/category | Updated values persist | Tool ID 14 was updated | PASS | `04_manager_update.png` |
| INF-04 | Valid delete policy | Tool has borrowing history | Attempt to delete tool 1 | Delete is rejected with a conflict message | Deletion was rejected | PASS | `05_delete_policy.png` |
| INF-05 | Required input constraint | Disposable MySQL database | Insert a tool with a blank name | `CHECK` constraint rejects the row | Verify with `verification.sql` | PENDING | `verification.sql` |
| INF-06 | Date-range constraint | Disposable MySQL database | Insert borrowing with return date before borrow date | Date `CHECK` rejects the row | Verify with `verification.sql` | PENDING | `verification.sql` |
| INF-07 | Duplicate unique value | Existing certification name | Insert a certification with a duplicate name | Unique constraint rejects the row | Verify with `verification.sql` | PENDING | `verification.sql` |
| INF-08 | Invalid foreign key | Member ID 9999 does not exist | Insert borrowing for member 9999 | Foreign key rejects the row | Verify with `verification.sql` | PENDING | `verification.sql` |
| INF-09 | Joined report | Seeded inventory and locations | Query `vw_tool_inventory` | Report returns eight inventory rows | Verify with `verification.sql` | PENDING | `verification.sql` |
| INF-10 | Report aggregate | Seeded tools with available/unavailable states | Group available tools by category | Categories remain visible and zero counts are correct | Verify with `verification.sql` | PENDING | `verification.sql` |
| INF-11 | Successful transaction | Tool 4 available; no active borrowing | Commit borrowing and availability update | Both changes commit | Passed in `BorrowingTransactionRollbackTest` | PASS | WEBDEV2 test report |
| INF-12 | Failed transaction rollback | Tool 5 available; no active borrowing | Fail after both related writes | Tool returns available and active borrowing count is zero | Passed in `BorrowingTransactionRollbackTest` | PASS | WEBDEV2 test report |
| INF-13 | Runtime privilege denial | Restricted `toolshare_app` account | Attempt `CREATE TABLE` | MySQL returns error 1142 | Previously verified | PASS | INFOMAN1 Week 15 evidence |
| INF-14 | Report privilege denial | Read-only report account | Attempt base-table `INSERT` | MySQL returns error 1142 | Previously verified | PASS | INFOMAN1 Week 15 evidence |
| INF-15 | Missing record | Authenticated application session | Request nonexistent tool ID 9999 | Application returns `404 Not Found` | API test passed | PASS | `SecurityApiTest` |
| INF-16 | Empty result | Disposable MySQL database | Query nonexistent tool or borrowing ID | Query returns zero rows without a broken join | Verify with `verification.sql` | PENDING | `verification.sql` |
| INF-17 | Query plan | Borrowing and tool indexes exist | Run the active-borrowing `EXPLAIN` query | Query plan identifies usable join/filter keys | Verify with `verification.sql` | PENDING | `verification.sql` |

## Application Automated Summary

```text
Tests run: 12
Failures: 0
Errors: 0
Skipped: 0
SQL Execution Status
The cases marked PENDING must be executed against: