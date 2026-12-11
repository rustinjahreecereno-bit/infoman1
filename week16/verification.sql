-- INFOMAN1 WEEK 16
-- ToolShare verification script
--
-- Prerequisite:
-- This script must run only against the disposable database
-- toolshare_week16_test.
--
-- Do not run this script against toolshare_week14 production data.
--
-- Expected database:
--   toolshare_week16_test
--
-- Expected application account:
--   toolshare_app@localhost

USE toolshare_week16_test;

-- =========================================================
-- 1. DATABASE IDENTITY AND STARTING DATASET
-- =========================================================

SELECT
    USER() AS connected_user,
    CURRENT_USER() AS authenticated_account,
    DATABASE() AS selected_database;

SHOW TABLES;

SELECT COUNT(*) AS tool_count
FROM tool;

SELECT COUNT(*) AS member_count
FROM member;

SELECT COUNT(*) AS borrowing_count
FROM borrowing;

SELECT
    tool_id,
    tool_name,
    is_available
FROM tool
ORDER BY tool_id;

SELECT
    tool_id,
    COUNT(*) AS active_borrowings
FROM borrowing
WHERE return_date IS NULL
GROUP BY tool_id
ORDER BY tool_id;

-- =========================================================
-- 2. REPORT VIEW VERIFICATION
-- =========================================================

-- Expected result for the seeded inventory: 8 rows.
SELECT COUNT(*) AS inventory_view_rows
FROM vw_tool_inventory;

SELECT
    tool_id,
    tool_name,
    category,
    purchase_date,
    location_code,
    location_description
FROM vw_tool_inventory
ORDER BY tool_id;

-- Expected report:
-- Garden = 3 available tools
-- Hand Tools = 1 available tool
-- Metalwork = 0 available tools
-- Power Tools = 2 available tools
--
-- COUNT(t.tool_id) is used so a category with zero available
-- tools remains visible with a count of zero.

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

-- =========================================================
-- 3. MISSING RECORD / EMPTY RESULT CASE
-- =========================================================

SELECT *
FROM vw_tool_inventory
WHERE tool_id = 9999;

SELECT *
FROM borrowing
WHERE borrow_id = 9999;

-- Both queries should return zero rows.

-- =========================================================
-- 4. REQUIRED-FIELD / CHECK CONSTRAINT TEST
-- =========================================================

-- Expected error:
-- tool_name violates chk_tool_name because it is blank.

START TRANSACTION;

INSERT INTO tool
(
    tool_name,
    category,
    purchase_date,
    location_code,
    is_available
)
VALUES
(
    '',
    'Testing',
    CURRENT_DATE,
    'C2',
    TRUE
);

ROLLBACK;

-- =========================================================
-- 5. DATE-RANGE CHECK CONSTRAINT TEST
-- =========================================================

-- Expected error:
-- return_date cannot be earlier than borrow_date.

START TRANSACTION;

SET @date_test_borrow_id =
    (
        SELECT COALESCE(MAX(borrow_id), 0) + 1
        FROM borrowing
    );

INSERT INTO borrowing
(
    borrow_id,
    member_id,
    tool_id,
    borrow_date,
    return_date
)
VALUES
(
    @date_test_borrow_id,
    6,
    4,
    '2026-12-11',
    '2026-12-10'
);

ROLLBACK;

-- =========================================================
-- 6. UNIQUE-VALUE CONFLICT TEST
-- =========================================================

-- Expected error:
-- cert_name violates uq_certification_name.

START TRANSACTION;

INSERT INTO certification
(
    cert_id,
    cert_name
)
VALUES
(
    99,
    'Power Tool Handling'
);

ROLLBACK;

-- =========================================================
-- 7. INVALID FOREIGN-KEY TEST
-- =========================================================

-- Expected error:
-- member_id 9999 does not exist.

START TRANSACTION;

SET @foreign_key_test_borrow_id =
    (
        SELECT COALESCE(MAX(borrow_id), 0) + 1
        FROM borrowing
    );

INSERT INTO borrowing
(
    borrow_id,
    member_id,
    tool_id,
    borrow_date,
    return_date
)
VALUES
(
    @foreign_key_test_borrow_id,
    9999,
    4,
    CURRENT_DATE,
    NULL
);

ROLLBACK;

-- =========================================================
-- 8. SUCCESSFUL MULTI-RECORD TRANSACTION
-- =========================================================

-- Preconditions:
-- Tool 4 is available.
-- Tool 4 has no active borrowing.
-- Member 6 exists.

START TRANSACTION;

SELECT
    tool_id,
    tool_name,
    is_available
FROM tool
WHERE tool_id = 4
FOR UPDATE;

SELECT COUNT(*) AS active_before_commit
FROM borrowing
WHERE tool_id = 4
  AND return_date IS NULL;

UPDATE tool
SET is_available = FALSE
WHERE tool_id = 4
  AND is_available = TRUE;

SELECT ROW_COUNT() AS tool_rows_changed;

SET @commit_borrow_id =
    (
        SELECT COALESCE(MAX(borrow_id), 0) + 1
        FROM borrowing
    );

INSERT INTO borrowing
(
    borrow_id,
    member_id,
    tool_id,
    borrow_date,
    return_date
)
VALUES
(
    @commit_borrow_id,
    6,
    4,
    CURRENT_DATE,
    NULL
);

SELECT
    tool_id,
    is_available
FROM tool
WHERE tool_id = 4;

SELECT
    borrow_id,
    member_id,
    tool_id,
    borrow_date,
    return_date
FROM borrowing
WHERE borrow_id = @commit_borrow_id;

COMMIT;

-- Verify both changes survived the commit.

SELECT
    tool_id,
    is_available
FROM tool
WHERE tool_id = 4;

SELECT
    borrow_id,
    member_id,
    tool_id,
    return_date
FROM borrowing
WHERE borrow_id = @commit_borrow_id;

-- Restore the disposable database state.

START TRANSACTION;

UPDATE borrowing
SET return_date = CURRENT_DATE
WHERE borrow_id = @commit_borrow_id
  AND return_date IS NULL;

UPDATE tool
SET is_available = TRUE
WHERE tool_id = 4;

COMMIT;

-- =========================================================
-- 9. FAILED POST-WRITE ROLLBACK
-- =========================================================

-- Preconditions:
-- Tool 5 is available.
-- Tool 5 has no active borrowing.
-- Member 6 exists.

START TRANSACTION;

SELECT
    tool_id,
    tool_name,
    is_available
FROM tool
WHERE tool_id = 5
FOR UPDATE;

SELECT COUNT(*) AS active_before_rollback
FROM borrowing
WHERE tool_id = 5
  AND return_date IS NULL;

UPDATE tool
SET is_available = FALSE
WHERE tool_id = 5
  AND is_available = TRUE;

SET @rollback_borrow_id =
    (
        SELECT COALESCE(MAX(borrow_id), 0) + 1
        FROM borrowing
    );

INSERT INTO borrowing
(
    borrow_id,
    member_id,
    tool_id,
    borrow_date,
    return_date
)
VALUES
(
    @rollback_borrow_id,
    6,
    5,
    CURRENT_DATE,
    NULL
);

-- Both writes exist inside the transaction before failure handling.

SELECT
    tool_id,
    is_available
FROM tool
WHERE tool_id = 5;

SELECT
    borrow_id,
    member_id,
    tool_id,
    return_date
FROM borrowing
WHERE borrow_id = @rollback_borrow_id;

-- Simulated failure after both related writes.
ROLLBACK;

-- Both changes must be gone after rollback.

SELECT
    tool_id,
    is_available
FROM tool
WHERE tool_id = 5;

SELECT COUNT(*) AS active_after_rollback
FROM borrowing
WHERE tool_id = 5
  AND return_date IS NULL;

-- Expected:
-- tool 5 is available.
-- active_after_rollback is zero.

-- =========================================================
-- 10. EXPLAIN AND INDEX ANALYSIS
-- =========================================================

SHOW INDEX FROM borrowing;

SHOW INDEX FROM tool;

EXPLAIN
SELECT
    b.borrow_id,
    b.member_id,
    b.tool_id,
    b.borrow_date,
    b.return_date,
    t.tool_name
FROM borrowing AS b
INNER JOIN tool AS t
    ON t.tool_id = b.tool_id
WHERE b.tool_id = 5
  AND b.return_date IS NULL
ORDER BY b.borrow_date DESC;

-- The query filters by borrowing.tool_id and joins by tool.tool_id.
-- idx_borrowing_tool supports the tool filter.
-- The primary key on tool.tool_id supports the join.
--
-- A composite index on (tool_id, return_date) could improve the
-- active-borrowing lookup for a larger dataset, but it adds write
-- and storage overhead. The current dataset is small, so the EXPLAIN
-- output is used for diagnosis rather than a benchmark.