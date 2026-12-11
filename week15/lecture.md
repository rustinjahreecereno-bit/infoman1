# INFOMAN1 - Week 15

## ToolShare Database Access Control

## 1. Project Continuation

This week continues the ToolShare database and application from Week 14.

The application remains in the connected WEBDEV2 repository:

https://github.com/rustinjahreecereno-bit/webdev2/tree/week15

The Infoman repository contains only the Week 15 SQL templates, documentation, and evidence.

The active database is:

`toolshare_week14`

The database engine is MySQL with InnoDB.

## 2. Database Identity Versus Application User

An application user is a person who logs into ToolShare as `reader` or `manager`.

A database identity is the MySQL account used by the Spring Boot backend to connect to MySQL.

These are separate security layers:

- Spring Security controls what an application user may do.
- MySQL privileges control what the backend database connection may do.

The browser must never receive the database username or password.

## 3. Permission Matrix

| Identity | Required Access | Forbidden Access |
|---|---|---|
| Schema maintainer | Create and alter database objects | None during authorized maintenance |
| `toolshare_app` | Required application table reads and CRUD | CREATE, ALTER, DROP, account administration |
| `toolshare_report` | SELECT on approved inventory view | Base-table writes and unrelated table reads |
| Application `READER` | Application read endpoints | Application mutations |
| Application `MANAGER` | Application reads and mutations | Database account administration |

The MySQL runtime account and Spring application roles serve different purposes.

## 4. Runtime Account

The runtime account is:

`toolshare_app`@`localhost`

The account is intended for Spring Boot runtime requests.

It receives only the permissions needed by the application:

- Tool reads and CRUD
- Borrowing reads, inserts, and updates
- Member reads
- Storage-location reads
- Certification and relationship reads
- Application-user reads for login

It does not receive:

- CREATE
- ALTER
- DROP
- GRANT OPTION
- User-management privileges

The application must use this account instead of MySQL root.

## 5. Reporting Account

The reporting account is:

`toolshare_report`@`localhost`

It receives SELECT access only to:

`toolshare_week14.vw_tool_inventory`

It does not receive direct access to the underlying base tables.

The reporting account is tested in a fresh session using:

`SELECT USER(), CURRENT_USER(), DATABASE();`

and:

`SHOW GRANTS;`

## 6. Host Scope

MySQL treats these as different accounts:

- `toolshare_app`@`localhost`
- `toolshare_app`@`%`

This project uses `localhost` because the Spring Boot application and MySQL server run on the same computer.

Broad wildcard host access is not used.

## 7. Least Privilege

The runtime account does not need schema-maintenance privileges to serve requests.

The schema is installed by an administrator or migration process. The application uses:

`spring.jpa.hibernate.ddl-auto=validate`

This validates the schema without attempting to create or alter tables during startup.

Separating schema maintenance from runtime access reduces the impact of a compromised application process.

## 8. View Security

The reporting user reads the approved `vw_tool_inventory` view instead of receiving broad access to every base table.

The view exposes the intended inventory report columns.

`SHOW CREATE VIEW` is used to inspect the view security context. The project must document whether the view uses definer or invoker security.

A view is not a security boundary if the same reporting user also has unrestricted SELECT access to all underlying tables.

## 9. Access-Control Tests

The Week 15 tests demonstrate:

1. Runtime identity and grants.
2. Reporting identity and grants.
3. Runtime application CRUD.
4. Runtime denial of an unauthorized schema operation.
5. Reporting user successful SELECT from the approved view.
6. Reporting user denied write to a base table.
7. Revoked report permission causing a denied SELECT.
8. Restored report permission allowing SELECT again.

Each test records:

- Identity
- Request or SQL statement
- Expected result
- Actual result
- Redacted error message
- Database effect

## 10. Diagnosis of a Real Configuration Issue

The application initially used the MySQL `root` account.

This was unsafe because root has administrative privileges unrelated to normal application requests. The Week 15 correction is to provision `toolshare_app` with limited table permissions and run the application with its password supplied through an environment variable.

The database password is not placed in:

- JavaScript
- Git
- Screenshots
- SQL committed to the repository
- API responses

## 11. Security Conclusion

Database privileges and application permissions are both necessary.

Spring Security prevents a `READER` from calling manager-only API mutations. MySQL privileges prevent the backend runtime connection from performing schema administration.

The combined design provides defense in depth without giving the browser or application runtime unnecessary administrative power.