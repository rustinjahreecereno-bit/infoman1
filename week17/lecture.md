# INFOMAN1 Week 17 Lecture — Release and Recovery

ToolShare uses a same-origin browser frontend and Spring Boot API. The browser
uses an authenticated server session; Spring Security checks role and CSRF;
controllers call transactional services; JPA persists to MySQL. The Week 17
SQL release in [`release/`](release/) is shared with the WEBDEV2 `week17`
branch and maps to the seven business entities and authentication entity in
the repository. Schema installation is a maintainer responsibility, while the
runtime identity has only data permissions and Hibernate validates rather
than changes the schema.

## Backup consistency and restore

An InnoDB `mysqldump --single-transaction` takes a consistent transactional
snapshot, but DDL during the export can invalidate consistency assumptions.
Freeze schema changes, export only the named project database, inspect the dump,
and import to a separately created empty target without source `CREATE
DATABASE`/`USE` commands. Verify table counts, selected rows, joined view
results, constraints, runtime grants, and a separate application workflow.
Database accounts/grants are not recreated by an ordinary dump and must be
provisioned on the target. Restore steps and the unexecuted status are
documented in [`restore_report.md`](restore_report.md).

## Portability and access control

The earlier dump embedded `root@localhost` view definers. That identity may not
exist on a new server. Week 17 views use `SQL SECURITY INVOKER`, eliminating
the source-specific DEFINER. The reporting account consequently has SELECT
only on the business tables needed for its views and on the approved views.
The application account has no `CREATE`, `ALTER`, `DROP`, `GRANT`, or global
privileges. Account names are stable, but passwords and host entries must be
set appropriately by an authorized local maintainer.

Application URL, username, and password are environment-driven. No real
credentials are committed, and the seed uses fictional rows without seeded
login accounts. The application and static files share one origin locally;
public deployment remains out of scope and would require HTTPS and reviewed
cookie/network settings. See [`setup.md`](setup.md) for exact steps.

## UAT finding and defense

Week 16 exposed that the first rollback test bypassed the production service.
It was changed to invoke `BorrowingService.create()` inside a transaction that
then fails; the observed rollback removed the borrowing and restored tool
availability. That is the measured UAT/test finding and repair. It does not
prove that a Week 17 database restore or packaged release has run. The honest
scenario results and pending gates are in [`uat.md`](uat.md).

For the Week 18 defense, present requirements and normalized relationships,
then CRUD, joined report, successful borrowing, forced rollback, restricted
runtime grants, and finally the separate restore verification. Use only
fictional records and demonstrate the application pointed at the restore
target, not the original source.
