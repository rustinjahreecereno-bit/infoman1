-- INFOMAN1 WEEK 13
-- ToolShare Database Views
-- Database: toolshare_week13

USE toolshare_week13;

-- 1. TOOL INVENTORY WITH STORAGE LOCATION
CREATE OR REPLACE VIEW vw_tool_inventory AS
SELECT
    t.tool_id,
    t.tool_name,
    t.category,
    t.purchase_date,
    t.location_code,
    sl.description AS location_description
FROM tool AS t
INNER JOIN storage_location AS sl
    ON t.location_code = sl.location_code;

-- 2. BORROWING DETAILS
CREATE OR REPLACE VIEW vw_borrowing_details AS
SELECT
    b.borrow_id,
    m.member_id,
    m.member_name,
    t.tool_id,
    t.tool_name,
    t.category,
    b.borrow_date,
    b.return_date,
    CASE
        WHEN b.return_date IS NULL THEN 'Active'
        ELSE 'Returned'
    END AS borrowing_status
FROM borrowing AS b
INNER JOIN member AS m
    ON b.member_id = m.member_id
INNER JOIN tool AS t
    ON b.tool_id = t.tool_id;

-- 3. TOOL CERTIFICATION REQUIREMENTS
CREATE OR REPLACE VIEW vw_tool_certifications AS
SELECT
    t.tool_id,
    t.tool_name,
    c.cert_id,
    c.cert_name
FROM tool_requirement AS tr
INNER JOIN tool AS t
    ON tr.tool_id = t.tool_id
INNER JOIN certification AS c
    ON tr.cert_id = c.cert_id;

-- 4. MEMBER CERTIFICATION RECORDS
CREATE OR REPLACE VIEW vw_member_certifications AS
SELECT
    m.member_id,
    m.member_name,
    c.cert_id,
    c.cert_name,
    mc.completion_date
FROM member_certification AS mc
INNER JOIN member AS m
    ON mc.member_id = m.member_id
INNER JOIN certification AS c
    ON mc.cert_id = c.cert_id;