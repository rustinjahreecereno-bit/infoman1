-- ToolShare Week 15 Access Control
-- No real passwords are stored in this file.

USE toolshare_week14;

-- Execute account creation manually with private passwords:
-- CREATE USER 'toolshare_app'@'localhost' IDENTIFIED BY 'PRIVATE_PASSWORD';
-- CREATE USER 'toolshare_report'@'localhost' IDENTIFIED BY 'PRIVATE_PASSWORD';

GRANT SELECT, INSERT, UPDATE, DELETE
ON toolshare_week14.tool
TO 'toolshare_app'@'localhost';

GRANT SELECT, INSERT, UPDATE
ON toolshare_week14.borrowing
TO 'toolshare_app'@'localhost';

GRANT SELECT
ON toolshare_week14.member
TO 'toolshare_app'@'localhost';

GRANT SELECT
ON toolshare_week14.storage_location
TO 'toolshare_app'@'localhost';

GRANT SELECT
ON toolshare_week14.certification
TO 'toolshare_app'@'localhost';

GRANT SELECT
ON toolshare_week14.member_certification
TO 'toolshare_app'@'localhost';

GRANT SELECT
ON toolshare_week14.tool_requirement
TO 'toolshare_app'@'localhost';

GRANT SELECT
ON toolshare_week14.app_user
TO 'toolshare_app'@'localhost';

GRANT SELECT
ON toolshare_week14.vw_tool_inventory
TO 'toolshare_report'@'localhost';

-- Identity verification
SELECT USER(), CURRENT_USER(), DATABASE();

-- Grant verification
SHOW GRANTS FOR 'toolshare_app'@'localhost';
SHOW GRANTS FOR 'toolshare_report'@'localhost';

-- Reporting view read test
SELECT *
FROM vw_tool_inventory
LIMIT 3;

-- Intentional denial tests are documented in checkpoint.md:
-- CREATE TABLE week15_denied_table (id INT);
-- INSERT INTO tool
-- (tool_name, category, purchase_date, location_code, is_available)
-- VALUES ('Report Denial Test', 'Testing', CURRENT_DATE, 'C2', TRUE);

-- Permission revocation test:
-- REVOKE SELECT
-- ON toolshare_week14.vw_tool_inventory
-- FROM 'toolshare_report'@'localhost';

-- Permission restoration:
-- GRANT SELECT
-- ON toolshare_week14.vw_tool_inventory
-- TO 'toolshare_report'@'localhost';