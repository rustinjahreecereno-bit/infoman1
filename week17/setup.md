# INFOMAN1 Week 17 Maintainer Setup

The canonical database bundle is in [`release/`](release/); the matching
application and expanded maintainer guide are in
[`docs/week17/setup.md`](../../docs/week17/setup.md). Both courses use the same
schema revision (`toolshare_week17`, revision 1).

## Install order

1. Create a new empty MySQL database as an authorized maintainer:
   `toolshare_week17`, using `utf8mb4` and `utf8mb4_0900_ai_ci`.
2. Run `release/schema.sql`.
3. Run `release/seed.sql`.
4. Run `release/views.sql`.
5. Copy `release/access_control.sql` to a private temporary file outside the
   repository, replace its local placeholders there, run it as the maintainer,
   then remove the private copy.
6. Configure `DB_URL`, `DB_USERNAME`, and `DB_PASSWORD`; provision fictional
   reader/manager logins from the application `provision-users` profile.
7. Build/run following `docs/week17/setup.md`; the application uses
   `ddl-auto=validate` and must not run as the schema owner.

The `provision-users` profile uses the runtime datasource to insert/update
`app_user`. Temporarily grant `INSERT, UPDATE` on that table to the runtime
identity before provisioning, then revoke both privileges immediately after
the provisioning process stops. The steady-state runtime identity needs only
`SELECT` on `app_user`; verify with `SHOW GRANTS`.

No separate migration history predates this release. Future changes require
reviewed forward-only SQL migrations, applied by a maintainer before the
application upgrade. Never drop or overwrite the working database during
installation or restore.

## Backup/restore summary

Use the commands and verification checklist in
[`restore_report.md`](restore_report.md). Export only the project database,
freeze DDL for the InnoDB snapshot, inspect the dump, restore to a separately
created empty target, provision grants independently, and test the application
with a target-specific `DB_URL`. The restore was not run for this checkpoint;
do not treat the documented commands as evidence of completion.
