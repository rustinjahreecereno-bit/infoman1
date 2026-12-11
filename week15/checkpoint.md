# INFOMAN1 Week 15 Checkpoint

## Project Information

- Project: ToolShare
- Course: INFOMAN1
- Infoman repository: `C:\Users\RUSTIN JAHREE CERENO\OneDrive\Documents\infoman1`
- Application repository: `C:\Users\RUSTIN JAHREE CERENO\OneDrive\Documents\webdev2`
- Application branch: `week15`
- Database engine: MySQL with InnoDB

The Week 15 database work continues the ToolShare application developed in WEBDEV2. The Infoman repository contains the database access-control documentation, SQL script, and evidence.

## Week 15 Objectives

This checkpoint demonstrates:

- Database identity verification
- Least-privilege database accounts
- Restricted application runtime access
- Read-only reporting access
- Denied schema modification
- Denied unauthorized data modification
- Permission revocation and restoration
- Successful application operation using a non-root account

## Database Accounts

### Application Runtime Account

The application uses:

```text
toolshare_app@localhost
```

The account is restricted to the tables and operations required by the application.

It has:

- `SELECT, INSERT, UPDATE, DELETE` on `tool`
- `SELECT, INSERT, UPDATE` on `borrowing`
- `SELECT` on lookup and authentication tables

It does not have permission to:

- Create tables
- Alter tables
- Drop tables
- Grant permissions
- Manage database users

### Reporting Account

The reporting account is:

```text
toolshare_report@localhost
```

It has only:

```text
SELECT on toolshare_week14.vw_tool_inventory
```

The reporting account cannot modify base tables.

## Access-Control Matrix

| Account | Resource | Permission | Result |
|---|---|---|---|
| `toolshare_app` | Application tables | Required CRUD permissions | PASS |
| `toolshare_app` | Database schema | CREATE denied | PASS |
| `toolshare_report` | `vw_tool_inventory` | SELECT allowed | PASS |
| `toolshare_report` | `tool` table | INSERT denied | PASS |
| `toolshare_report` | Reporting view after REVOKE | SELECT denied | PASS |
| `toolshare_report` | Reporting view after GRANT | SELECT restored | PASS |

## Runtime Identity Verification

The application database connection reported:

```text
USER(): toolshare_app@localhost
CURRENT_USER(): toolshare_app@localhost
DATABASE(): toolshare_week14
```

The application started successfully using `toolshare_app` instead of the MySQL root account.

Status: PASS

## Application Runtime Test

The application was tested with the restricted runtime account.

Verified operations:

- Tool inventory loaded successfully.
- Borrowing records loaded successfully.
- A manager created a temporary tool through the browser.
- The manager deleted the temporary tool through the browser.
- The temporary test record was removed after testing.

Status: PASS

## Schema-Denial Test

The runtime account attempted to create a table:

```sql
CREATE TABLE week15_denied_table (id INT);
```

The database rejected the operation:

```text
ERROR 1142 (42000):
CREATE command denied to user 'toolshare_app'@'localhost'
```

Status: PASS

## Reporting View Test

The reporting account successfully queried:

```sql
SELECT * FROM vw_tool_inventory LIMIT 3;
```

The query returned inventory rows including:

- Cordless Drill
- Circular Saw
- Angle Grinder

Status: PASS

## Reporting Write-Denial Test

The reporting account attempted to insert a row into the base `tool` table.

The database rejected the operation:

```text
ERROR 1142 (42000):
INSERT command denied to user 'toolshare_report'@'localhost'
```

Status: PASS

## Permission Revocation Test

The reporting permission was revoked:

```sql
REVOKE SELECT
ON toolshare_week14.vw_tool_inventory
FROM 'toolshare_report'@'localhost';
```

After the revoke, the reporting account could no longer query the reporting view.

Status: PASS

## Permission Restoration Test

The reporting permission was restored:

```sql
GRANT SELECT
ON toolshare_week14.vw_tool_inventory
TO 'toolshare_report'@'localhost';
```

The reporting account successfully queried the view again.

Status: PASS

## Security Principles Demonstrated

### Least Privilege

Each account received only the permissions required for its purpose.

### Separation of Duties

The application account and reporting account have different responsibilities and privileges.

### Database Enforcement

Unauthorized operations were rejected by MySQL itself, not only by the application interface.

### View-Based Reporting

The reporting user reads from a controlled view instead of receiving broad access to all base tables.

### Credential Protection

Passwords are not included in the repository, documentation, SQL scripts, or evidence files.

## Deliverables

- `week15/access_control.sql`
- `week15/lecture.md`
- `week15/checkpoint.md`
- `week15/evidence/access_control_results.md`
- `week15/evidence/`

## Final Status

All Week 15 database access-control requirements were completed and verified successfully.