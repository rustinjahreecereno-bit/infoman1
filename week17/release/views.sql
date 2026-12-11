-- Views use INVOKER security: no source-host root DEFINER is embedded.
-- Re-running this file replaces only these named views; it does not touch data.

CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_tool_inventory AS
SELECT
    t.tool_id,
    t.tool_name,
    t.category,
    t.purchase_date,
    t.location_code,
    sl.description AS location_description,
    t.is_available
FROM tool AS t
JOIN storage_location AS sl ON sl.location_code = t.location_code;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_borrowing_details AS
SELECT
    b.borrow_id,
    m.member_id,
    m.member_name,
    t.tool_id,
    t.tool_name,
    t.category,
    b.borrow_date,
    b.return_date,
    CASE WHEN b.return_date IS NULL THEN 'Active' ELSE 'Returned' END
        AS borrowing_status
FROM borrowing AS b
JOIN member AS m ON m.member_id = b.member_id
JOIN tool AS t ON t.tool_id = b.tool_id;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_member_certifications AS
SELECT
    m.member_id,
    m.member_name,
    c.cert_id,
    c.cert_name,
    mc.completion_date
FROM member_certification AS mc
JOIN member AS m ON m.member_id = mc.member_id
JOIN certification AS c ON c.cert_id = mc.cert_id;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_tool_certifications AS
SELECT
    t.tool_id,
    t.tool_name,
    c.cert_id,
    c.cert_name
FROM tool_requirement AS tr
JOIN tool AS t ON t.tool_id = tr.tool_id
JOIN certification AS c ON c.cert_id = tr.cert_id;
