/*
ToolShare final-release privilege template.

Run after schema.sql and views.sql with an authorized database maintainer.
Replace placeholders only in a private copy outside the repository. If an
account already exists, inspect it and grant/reuse intentionally; do not
blindly rerun CREATE USER. Host entries are for a same-machine local install.

Target database: toolshare_week18
*/

CREATE USER 'toolshare_app_week18'@'localhost'
IDENTIFIED BY '<SET_LOCAL_RANDOM_RUNTIME_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
ON toolshare_week18.tool
TO 'toolshare_app_week18'@'localhost';

GRANT SELECT, INSERT, UPDATE, DELETE
ON toolshare_week18.borrowing
TO 'toolshare_app_week18'@'localhost';

GRANT SELECT
ON toolshare_week18.member
TO 'toolshare_app_week18'@'localhost';

GRANT SELECT
ON toolshare_week18.storage_location
TO 'toolshare_app_week18'@'localhost';

GRANT SELECT
ON toolshare_week18.app_user
TO 'toolshare_app_week18'@'localhost';

GRANT SELECT
ON toolshare_week18.certification
TO 'toolshare_app_week18'@'localhost';

GRANT SELECT
ON toolshare_week18.member_certification
TO 'toolshare_app_week18'@'localhost';

GRANT SELECT
ON toolshare_week18.tool_requirement
TO 'toolshare_app_week18'@'localhost';

CREATE USER 'toolshare_report_week18'@'localhost'
IDENTIFIED BY '<SET_DIFFERENT_LOCAL_RANDOM_REPORT_PASSWORD>';

-- INVOKER views require read access to underlying tables. This account gets no
-- app_user access and no data modification privileges.
GRANT SELECT ON toolshare_week18.tool
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.storage_location
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.borrowing
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.member
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.member_certification
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.certification
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.tool_requirement
TO 'toolshare_report_week18'@'localhost';

GRANT SELECT ON toolshare_week18.vw_tool_inventory
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.vw_borrowing_details
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.vw_member_certifications
TO 'toolshare_report_week18'@'localhost';
GRANT SELECT ON toolshare_week18.vw_tool_certifications
TO 'toolshare_report_week18'@'localhost';

SHOW GRANTS FOR 'toolshare_app_week18'@'localhost';
SHOW GRANTS FOR 'toolshare_report_week18'@'localhost';

-- One-time user provisioning: the application runner needs INSERT, UPDATE.
-- Apply this grant as a maintainer immediately before provisioning, then
-- revoke immediately afterward. Keep only app_user SELECT during normal runs.
-- GRANT INSERT, UPDATE ON toolshare_week18.app_user
-- TO 'toolshare_app_week18'@'localhost';
-- REVOKE INSERT, UPDATE ON toolshare_week18.app_user
-- FROM 'toolshare_app_week18'@'localhost';

-- Verify after reconnecting as each identity:
-- SELECT USER(), CURRENT_USER(), DATABASE();
-- SHOW GRANTS;
-- SELECT * FROM toolshare_week18.vw_tool_inventory;
-- As the report user, this write must fail:
-- UPDATE toolshare_week18.tool SET is_available = FALSE WHERE tool_id = 1801;
