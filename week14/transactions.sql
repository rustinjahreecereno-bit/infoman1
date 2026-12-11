/*
INFOMAN1 Week 14 Transaction Scenarios
ToolShare borrowing workflow

Prerequisites:
- Run against a disposable clone of toolshare_week14.
- The clone must contain the Week 14 is_available column.
- Member 6 must exist.
- Tools 4, 5, and 8 must be available before starting.
- Do not run this script against production data.

Invariant:
A tool with is_available = FALSE must have one active borrowing
with return_date IS NULL. A tool with is_available = TRUE must not
have an active borrowing.
*/

USE toolshare_week14;

SELECT 'INITIAL STATE' AS scenario;

SELECT
    t.tool_id,
    t.tool_name,
    t.is_available,
    COUNT(b.borrow_id) AS active_borrowings
FROM tool t
LEFT JOIN borrowing b
    ON b.tool_id = t.tool_id
   AND b.return_date IS NULL
WHERE t.tool_id IN (4, 5, 8)
GROUP BY t.tool_id, t.tool_name, t.is_available
ORDER BY t.tool_id;


/*
============================================================
1. SUCCESSFUL ATOMIC BORROWING
============================================================

Tool 8 and the new borrowing record are committed together.
*/

START TRANSACTION;

SELECT tool_id, tool_name, is_available
FROM tool
WHERE tool_id = 8
FOR UPDATE;

UPDATE tool
SET is_available = FALSE
WHERE tool_id = 8
  AND is_available = TRUE;

SELECT ROW_COUNT() AS tool_rows_changed;

INSERT INTO borrowing (
    member_id,
    tool_id,
    borrow_date,
    return_date
)
VALUES (
    6,
    8,
    CURRENT_DATE,
    NULL
);

SET @successful_borrow_id = LAST_INSERT_ID();

SELECT
    @successful_borrow_id AS borrow_id,
    6 AS member_id,
    8 AS tool_id;

COMMIT;

SELECT
    t.tool_id,
    t.tool_name,
    t.is_available,
    b.borrow_id,
    b.member_id,
    b.borrow_date,
    b.return_date
FROM tool t
LEFT JOIN borrowing b
    ON b.tool_id = t.tool_id
   AND b.return_date IS NULL
WHERE t.tool_id = 8;


/*
============================================================
2. CONTROLLED FAILURE AND FULL ROLLBACK
============================================================

Tool 5 is changed first. A borrowing row is then inserted.
The deliberate SIGNAL represents a controlled application failure.
The following ROLLBACK must be executed in the same session.
*/

START TRANSACTION;

SELECT tool_id, tool_name, is_available
FROM tool
WHERE tool_id = 5
FOR UPDATE;

UPDATE tool
SET is_available = FALSE
WHERE tool_id = 5
  AND is_available = TRUE;

SELECT ROW_COUNT() AS first_write_rows_changed;

INSERT INTO borrowing (
    member_id,
    tool_id,
    borrow_date,
    return_date
)
VALUES (
    6,
    5,
    CURRENT_DATE,
    NULL
);

SET @failed_borrow_id = LAST_INSERT_ID();

SELECT
    @failed_borrow_id AS inserted_before_failure,
    5 AS tool_id;

SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Deliberate failure after both related writes.';

-- After observing the deliberate error, execute this in the same session:
ROLLBACK;

SELECT
    t.tool_id,
    t.tool_name,
    t.is_available,
    COUNT(b.borrow_id) AS active_borrowings
FROM tool t
LEFT JOIN borrowing b
    ON b.tool_id = t.tool_id
   AND b.return_date IS NULL
WHERE t.tool_id = 5
GROUP BY t.tool_id, t.tool_name, t.is_available;


/*
Expected failure result:

- Tool 5 is available again.
- No active borrowing exists for Tool 5.
- The inserted borrowing is not persisted.
*/


/*
============================================================
3. SAVEPOINT ROLLBACK
============================================================

The first mutation remains after ROLLBACK TO SAVEPOINT.
The second mutation is removed.
A final full ROLLBACK removes the first mutation too.
*/

START TRANSACTION;

SELECT tool_id, tool_name, is_available
FROM tool
WHERE tool_id = 4
FOR UPDATE;

UPDATE tool
SET is_available = FALSE
WHERE tool_id = 4
  AND is_available = TRUE;

SELECT ROW_COUNT() AS first_mutation_rows_changed;

SAVEPOINT after_tool_update;

INSERT INTO borrowing (
    member_id,
    tool_id,
    borrow_date,
    return_date
)
VALUES (
    6,
    4,
    CURRENT_DATE,
    NULL
);

SET @savepoint_borrow_id = LAST_INSERT_ID();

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
WHERE borrow_id = @savepoint_borrow_id;

ROLLBACK TO SAVEPOINT after_tool_update;

SELECT
    tool_id,
    is_available
FROM tool
WHERE tool_id = 4;

SELECT
    COUNT(*) AS borrowing_rows_after_savepoint_rollback
FROM borrowing
WHERE borrow_id = @savepoint_borrow_id;


/*
Expected savepoint result:

- Tool 4 remains unavailable inside the transaction.
- The borrowing inserted after the savepoint is gone.
*/

ROLLBACK;

SELECT
    t.tool_id,
    t.tool_name,
    t.is_available,
    COUNT(b.borrow_id) AS active_borrowings
FROM tool t
LEFT JOIN borrowing b
    ON b.tool_id = t.tool_id
   AND b.return_date IS NULL
WHERE t.tool_id = 4
GROUP BY t.tool_id, t.tool_name, t.is_available;


/*
Expected final result:

- Tool 4 is available again.
- No active borrowing remains from the savepoint scenario.
*/