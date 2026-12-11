# ToolShare Week 15 Access-Control Results

## Database Identity

The application uses the restricted runtime account:

```text
USER(): toolshare_app@localhost
CURRENT_USER(): toolshare_app@localhost
DATABASE(): toolshare_week14
```

The application successfully started using `toolshare_app` instead of `root`.

## Runtime Account Grants

The runtime account has only the permissions required by the application:

```text
SELECT, INSERT, UPDATE, DELETE on tool
SELECT, INSERT, UPDATE on borrowing
SELECT on member
SELECT on storage_location
SELECT on certification
SELECT on member_certification
SELECT on tool_requirement
SELECT on app_user
```

The runtime account does not have permission to create database tables.

## Runtime Schema-Denial Test

Attempted operation:

```sql
CREATE TABLE week15_denied_table (id INT);
```

Result:

```text
ERROR 1142 (42000):
CREATE command denied to user 'toolshare_app'@'localhost'
```

Status: PASS

## Runtime Application Test

The Spring Boot application started successfully using the restricted database account.

Verified application behavior:

- Tool inventory loaded successfully.
- Borrowing records loaded successfully.
- Manager created a temporary tool through the browser.
- Manager deleted the temporary tool through the browser.
- The temporary test record was removed after testing.

Status: PASS

## Report Account Identity

The report account connected successfully:

```text
USER(): toolshare_report@localhost
CURRENT_USER(): toolshare_report@localhost
DATABASE(): toolshare_week14
```

## Report Account Grants

The report account has only:

```text
SELECT on toolshare_week14.vw_tool_inventory
```

## Report View Read Test

The report account successfully queried the reporting view:

```sql
SELECT * FROM vw_tool_inventory LIMIT 3;
```

Sample result:

```text
Cordless Drill
Circular Saw
Angle Grinder
```

Status: PASS

## Report Base-Table Write-Denial Test

Attempted operation:

```sql
INSERT INTO tool
(tool_name, category, purchase_date, location_code, is_available)
VALUES
('Report Denial Test', 'Testing', CURRENT_DATE, 'C2', TRUE);
```

Result:

```text
ERROR 1142 (42000):
INSERT command denied to user 'toolshare_report'@'localhost'
```

Status: PASS

## Revoke Permission Test

The report permission was revoked:

```sql
REVOKE SELECT
ON toolshare_week14.vw_tool_inventory
FROM 'toolshare_report'@'localhost';
```

After revocation, the report account could no longer access the database view.

Result:

```text
Access denied for user 'toolshare_report'@'localhost'
```

Status: PASS

## Permission Restoration

The report permission was restored:

```sql
GRANT SELECT
ON toolshare_week14.vw_tool_inventory
TO 'toolshare_report'@'localhost';
```

The report account successfully queried the view again.

Status: PASS

## Final Result

All Week 15 access-control tests passed.

No passwords are stored in this evidence file.