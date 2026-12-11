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
The verification script explains an active-borrowing lookup: