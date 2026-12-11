/*
ToolShare Week 17 privilege template.

Prerequisites:
- Run after schema.sql and views.sql, using an authorized database maintainer.
- Replace each password placeholder locally before execution.
- Do not commit the edited copy or put passwords in shell history.
- If an account already exists, inspect its grants and alter/reuse it; do not
  blindly rerun CREATE USER.
- These host entries are for a local application on the same machine only.

Target database: toolshare_week17
*/

CREATE USER 'toolshare_app_week17'@'localhost'
IDENTIFIED BY '<SET_A_LOCAL_RANDOM_RUNTIME_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
ON toolshare_week17.tool
TO 'toolshare_app_week17'@'localhost';

GRANT SELECT, INSERT, UPDATE
ON toolshare_week17.borrowing
TO 'toolshare_app_week17'@'localhost';

GRANT SELECT
ON toolshare_week17.member
TO 'toolshare_app_week17'@'localhost';

GRANT SELECT
ON toolshare_week17.storage_location
TO 'toolshare_app_week17'@'localhost';

GRANT SELECT
ON toolshare_week17.app_user
TO 'toolshare_app_week17'@'localhost';

CREATE USER 'toolshare_report_week17'@'localhost'
IDENTIFIED BY '<SET_A_SEPARATE_LOCAL_RANDOM_REPORT_PASSWORD>';

-- INVOKER views require SELECT on their underlying tables. This account is
-- read-only and intentionally receives no app_user access or write privileges.
GRANT SELECT
ON toolshare_week17.tool
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.storage_location
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.borrowing
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.member
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.member_certification
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.certification
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.tool_requirement
TO 'toolshare_report_week17'@'localhost';

GRANT SELECT
ON toolshare_week17.vw_tool_inventory
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.vw_borrowing_details
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.vw_member_certifications
TO 'toolshare_report_week17'@'localhost';
GRANT SELECT
ON toolshare_week17.vw_tool_certifications
TO 'toolshare_report_week17'@'localhost';

SHOW GRANTS FOR 'toolshare_app_week17'@'localhost';
SHOW GRANTS FOR 'toolshare_report_week17'@'localhost';

-- One-time account provisioning only: grant the next two privileges as the
-- maintainer immediately before using the application's provision-users
-- profile, then revoke them immediately after it exits. Do not leave them in
-- the normal runtime grant set.
-- GRANT INSERT, UPDATE
-- ON toolshare_week17.app_user
-- TO 'toolshare_app_week17'@'localhost';
-- REVOKE INSERT, UPDATE
-- ON toolshare_week17.app_user
-- FROM 'toolshare_app_week17'@'localhost';

-- Verify each identity after reconnecting in a separate client session:
-- SELECT USER(), CURRENT_USER(), DATABASE();
-- SHOW GRANTS;
-- SELECT * FROM toolshare_week17.vw_tool_inventory;
-- As the report user, this write must be denied:
-- UPDATE toolshare_week17.tool SET is_available = FALSE WHERE tool_id = 1701;
