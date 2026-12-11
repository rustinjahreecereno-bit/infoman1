# INFOMAN1 Final Defense Notes

## Relational design and normalization

The final release models storage locations, members, certifications, tools,
borrowings, member certifications, tool requirements, and application users.
The relevant DDL is [`release/schema.sql`](release/schema.sql).

`tool_id` determines the tool's descriptive fields and location code;
`location_code` determines the location description. Keeping location
description in `storage_location` avoids repeating it for each tool and avoids
update anomalies when a location is renamed. `member` and `certification` are
independent entities; `member_certification` and `tool_requirement` represent
many-to-many relationships with composite primary keys. `borrowing` is a
history relation with member/tool foreign keys and a date check. `ON DELETE
RESTRICT` preserves referenced rows and history. App users are kept separate
from MySQL database identities and hold only BCrypt password hashes.

The seed in [`release/seed.sql`](release/seed.sql) is fictional and contains no
account credentials. [`release/views.sql`](release/views.sql) defines four
join-based views using `SQL SECURITY INVOKER`. The report identity receives
only `SELECT` on the views and the required base tables, with no writes or
`app_user` access. The final schema allows `toolshare_report_week18` to read
inventory, borrowing, member certification, and tool certification results.
Actual output and base-data-change proof must be captured in the final
rehearsal; it is not claimed here.

## ACID, application workflow, and savepoint

Borrowing creation runs in one service transaction: lock the target tool,
validate current availability/no active borrowing, insert the borrowing, and
mark the tool unavailable. Return likewise locks rows and updates the return
date and availability in one boundary. Pessimistic locking prevents two
concurrent requests from both successfully borrowing the same tool. Service
tests pass, but database-backed success and post-write rollback evidence still
needs a live run.

[`release/transaction_demo.sql`](release/transaction_demo.sql) demonstrates
SQL partial rollback: update tool 1801, establish a savepoint, insert a
borrowing, then `ROLLBACK TO SAVEPOINT` removes only the insert while retaining
the tool update in the open transaction. The final `ROLLBACK` undoes the
remaining update. Run it only on a fresh disposable database and capture all
three query result sets. This SQL exercise is separate from the application's
Spring transaction test; neither substitutes for the other.

## Portability and privileges

The schema and SQL scripts target MySQL 8.0.16 or later. Create an empty target
first; the schema does not drop objects or issue `CREATE DATABASE`/`USE`.
`access_control.sql` uses separate local runtime and report identities and
contains no real passwords. Runtime access is limited to Tool/Borrowing CRUD
plus SELECT on schema tables required for app reads and Hibernate validation;
the report account gets only SELECT on report views and their base tables. It
is a maintainer template, not an automatically executed application migration.
Provision app users with a temporary
`app_user` write grant, then revoke and reconnect to verify the steady-state
privileges. Do not grant the application or report identity DDL, grant option,
or MySQL administration privileges.

For backup, freeze DDL, dump only the project database, inspect the output for
source-specific database statements and view definers, then restore into a
separately created empty target. Recreate grants from the sanitized template;
ordinary dumps do not restore MySQL accounts. Compare counts, selected
business rows, view results and constraints, and point a separately configured
application at the target. An authorized maintainer must resolve any
source-specific DEFINER found in an export. Never overwrite the original
database.

## Actual limitations and defense preparation

Focused service tests and a compile/package build passed, but the live MySQL
schema install, application startup, restore, report grant denial, SQL
savepoint execution, and complete acceptance matrix remain unverified. Docker
and Node.js are unavailable here. Refer to [`test_matrix.md`](test_matrix.md)
for exact evidence status. No video, timestamp, signed-out playback check, or
contributor declaration has been supplied yet.

Each assessed student must describe their own change, explain a real
application transaction code path, and diagnose a defect from their own
experience. Do not present these shared notes as an individual declaration.
