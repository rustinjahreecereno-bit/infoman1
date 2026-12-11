-- Run only against a fresh disposable database created from this release seed.
-- This demonstrates savepoint rollback (partial) followed by transaction
-- rollback (full). Do not run against a working or production database.

START TRANSACTION;

UPDATE tool
SET is_available = FALSE
WHERE tool_id = 1801 AND is_available = TRUE;

SAVEPOINT after_tool_update;

INSERT INTO borrowing (borrow_date, return_date, member_id, tool_id)
VALUES (CURRENT_DATE, NULL, 1801, 1801);

-- Before partial rollback: tool 1801 is unavailable and has an active borrowing.
SELECT tool_id, is_available FROM tool WHERE tool_id = 1801;
SELECT borrow_id, member_id, tool_id, return_date
FROM borrowing
WHERE tool_id = 1801 AND return_date IS NULL;

ROLLBACK TO SAVEPOINT after_tool_update;

-- After partial rollback: the borrowing insert is undone; tool remains false.
SELECT tool_id, is_available FROM tool WHERE tool_id = 1801;
SELECT borrow_id, member_id, tool_id, return_date
FROM borrowing
WHERE tool_id = 1801 AND return_date IS NULL;

ROLLBACK;

-- After full rollback: seed tool is available; no new active borrowing remains.
SELECT tool_id, is_available FROM tool WHERE tool_id = 1801;
SELECT borrow_id, member_id, tool_id, return_date
FROM borrowing
WHERE tool_id = 1801 AND return_date IS NULL;
