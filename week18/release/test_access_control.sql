/*
Optional test-only identity for toolshare_week18_test.
Use a private copy and a password different from the runtime identity.
This account must never be configured for the packaged application.
*/

CREATE USER 'toolshare_test_week18'@'localhost'
IDENTIFIED BY '<SET_LOCAL_RANDOM_TEST_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
ON toolshare_week18_test.tool
TO 'toolshare_test_week18'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE
ON toolshare_week18_test.borrowing
TO 'toolshare_test_week18'@'localhost';
GRANT SELECT
ON toolshare_week18_test.member
TO 'toolshare_test_week18'@'localhost';
GRANT SELECT
ON toolshare_week18_test.storage_location
TO 'toolshare_test_week18'@'localhost';
GRANT SELECT
ON toolshare_week18_test.app_user
TO 'toolshare_test_week18'@'localhost';
GRANT SELECT
ON toolshare_week18_test.certification
TO 'toolshare_test_week18'@'localhost';
GRANT SELECT
ON toolshare_week18_test.member_certification
TO 'toolshare_test_week18'@'localhost';
GRANT SELECT
ON toolshare_week18_test.tool_requirement
TO 'toolshare_test_week18'@'localhost';

SHOW GRANTS FOR 'toolshare_test_week18'@'localhost';
