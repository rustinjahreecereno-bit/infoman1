# INFOMAN1 Week 16 Lecture

## ToolShare Feature-Complete Verification

Week 16 continues the ToolShare database and authenticated WEBDEV2 application.

Application repository:

```text
https://github.com/rustinjahreecereno-bit/webdev2/tree/week16
The database verification uses the dedicated disposable database:
toolshare_week16_test
The normal runtime database remains separate from the test database.
Test Choice 1: Constraint Verification
The first test choice verifies database constraints directly in MySQL.

The verification script tests:
- Blank tool names
- Invalid borrowing dates
- Duplicate certification names
- Invalid member foreign keys
- Missing records
These tests are executed against MySQL because an in-memory database would not prove the actual MySQL constraint behavior.

Expected outcomes:
- Blank values are rejected by CHECK constraints.
- A return date earlier than the borrow date is rejected.
- Duplicate certification names are rejected by the unique key.
- Invalid member IDs are rejected by the foreign key.
- Missing records produce zero-row results.
Test Choice 2: Report Verification
The main inventory report is:
vw_tool_inventory
The view joins tool to storage_location and returns:
- Tool ID
- Tool name
- Category
- Purchase date
- Storage location
- Location description
The expected seeded inventory contains eight tools.

The category availability report uses a LEFT JOIN:
SELECT
    categories.category,
    COUNT(t.tool_id) AS available_tool_count
FROM (
    SELECT DISTINCT category
    FROM tool
) AS categories
LEFT JOIN tool AS t
    ON t.category = categories.category
   AND t.is_available = TRUE
GROUP BY categories.category
ORDER BY categories.category;
Expected values:
Category	Expected Available Tools
Garden	3
Hand Tools	1
Metalwork	0
Power Tools	2


COUNT(t.tool_id) is important because it returns zero for a category with no matching available tool. Using COUNT(*) would incorrectly count the preserved category row as one.
Test Choice 3: Transaction Verification
The transaction tests verify that the borrowing record and tool availability state agree.

The successful transaction:
1. Locks the tool row.
2. Changes the tool to unavailable.
3. Inserts an active borrowing.
4. Commits both changes.
5. Verifies both changes after commit.
6. Restores the disposable database state.
The rollback transaction:
1. Locks the tool row.
2. Changes the tool to unavailable.
3. Inserts a borrowing record.
4. Simulates failure after both writes.
5. Rolls back the transaction.
6. Verifies that the tool is available again.
7. Verifies that no active borrowing remains.
The application integration test also invokes the real Spring-managed BorrowingService and confirms the rollback across the production transaction boundary.
Cross-Layer Diagnosis
During the first Week 16 Maven test run, the application context failed with:
Unable to determine Dialect without JDBC metadata
The interface and service code were not the root cause.

The diagnosis path was:
Maven test
→ Spring test context
→ datasource configuration
→ Hibernate JDBC metadata
→ MySQL connection
The cause was missing isolated test configuration. The tests did not have a dedicated database URL and temporary test password environment variable.

The repair was:
- Create toolshare_week16_test.
- Import the ToolShare schema and seed data.
- Add application-test.properties.
- Run with spring.profiles.active=test.
- Supply DB_TEST_PASSWORD only for the test process.
After the repair, all automated tests passed.
EXPLAIN Analysis
The verification script explains an active-borrowing lookup:# INFOMAN1 Week 16 Lecture

## ToolShare Feature-Complete Verification

Week 16 verifies that the ToolShare database and connected WEBDEV2 application work together through valid and invalid workflows.

The application branch is:

```text
https://github.com/rustinjahreecereno-bit/webdev2/tree/week16
The dedicated verification database is:
toolshare_week16_test
The normal application database is kept separate from the disposable verification database.
Test Choice 1: Constraint Verification
The first test choice verifies that MySQL remains the final integrity guardrail.

The verification script tests:
- Blank tool names rejected by a CHECK constraint.
- Return dates earlier than borrow dates rejected.
- Duplicate certification names rejected by a unique constraint.
- Invalid member references rejected by a foreign key.
These tests are executed against MySQL rather than only through Java or an in-memory database.

The expected result is that each invalid statement fails and the surrounding transaction is rolled back.
Test Choice 2: Report Verification
The inventory report is based on:
vw_tool_inventory
The view joins tool and storage_location using location_code.

The expected seeded inventory report contains eight tools.

The report query also groups available tools by category.

Expected available-tool totals:
Category	Expected Available Tools
Garden	3
Hand Tools	1
Metalwork	0
Power Tools	2


The report uses:
COUNT(t.tool_id)
instead of COUNT(*).

This is important because the query uses a LEFT JOIN. A category with no available tools must remain visible with a count of zero rather than incorrectly contributing one row.

The actual values are verified by running verification.sql and comparing the returned rows with the expected dataset.
Test Choice 3: Transaction Verification
The transaction tests verify that borrowing changes two related records atomically:
1. The borrowing record is inserted.
2. The tool availability is changed.
The successful transaction must commit both changes.

The failed transaction writes both changes and then rolls back. After rollback:
- The tool is available again.
- No active borrowing remains from the failed operation.
- No partial change remains.
The WEBDEV2 integration test invokes the real Spring-managed BorrowingService. It does not only test repository statements.
Cross-Layer Diagnosis
An early Maven test run failed with:
Unable to determine Dialect without JDBC metadata
The interface and service code were not the root cause. The failure occurred while Spring was building the persistence context.

The diagnosis path was:
Maven test command
→ Spring test profile
→ datasource configuration
→ MySQL connection
→ Hibernate JDBC metadata
→ entity manager initialization
The cause was missing isolated test-database configuration and a missing test password environment variable.

The repair was to:
- Create toolshare_week16_test.
- Import the ToolShare schema and fictional seed data.
- Add application-test.properties.
- Supply DB_TEST_PASSWORD only during test execution.
- Keep the normal runtime database separate.
After the repair, all automated tests passed.
EXPLAIN Interpretation
The verification script explains an active-borrowing query that filters by:
borrowing.tool_id
borrowing.return_date
and joins to:
tool.tool_id
The existing idx_borrowing_tool index is a candidate for the tool_id filter.

The primary key on tool.tool_id supports the join to the tool table.

A composite index on:
(tool_id, return_date)
could make active-borrowing searches more selective on a larger dataset. However, adding an index increases storage use and write cost. The current dataset is small, so the EXPLAIN output is used for diagnosis rather than a performance benchmark.

The actual plan output is stored in the Week 16 evidence folder.
Application and Database Relationship
The application and database responsibilities are separate:
- Browser forms provide user interaction.
- Spring controllers bind requests and return HTTP responses.
- Services enforce business rules and transaction boundaries.
- JPA repositories execute database operations.
- MySQL enforces keys, constraints, permissions, and durability.
- Views provide controlled reporting results.
A successful browser message alone is not sufficient evidence. The relevant database rows are inspected after application operations.
Security and Access Control
The application runs with the restricted toolshare_app database account.

The reporting account has read-only access to the reporting view.

The database rejects:
- Unauthorized schema changes.
- Unauthorized report writes.
- Invalid foreign-key references.
- Duplicate unique values.
The INFOMAN1 Week 15 access-control evidence remains part of the cumulative project verification.
Limitations
- The verification database contains a small fictional dataset.
- Browser acceptance evidence is manual.
- The verification script must be run against the disposable database.
- The test data is not intended for production performance benchmarking.
- EXPLAIN results can vary with database statistics and dataset size.