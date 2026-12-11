# INFOMAN1 Week 18 Setup, Backup, and Restore

## Release identity and prerequisites

- Application repository: `rustinjahreecereno-bit/webdev2`
- Application branch: `finals` (push still pending)
- Shared database release: `toolshare_week18`, revision 1
- Database scripts: [`release/`](release/)
- Target: MySQL 8.0.16 or later, InnoDB, `utf8mb4`
- Application instructions: [`docs/week18/setup.md`](../../docs/week18/setup.md)

Use fictional data and a new disposable database. Do not use MySQL system
databases, root as the app identity, or a personal/production database.

## Install objects in order

At MySQL prompt as an authorized maintainer:

```sql
CREATE DATABASE toolshare_week18
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
EXIT;
```

In Windows `cmd.exe`, from the repository root, import:

```text
mysql -u <maintainer_user> -p toolshare_week18 < infoman1\week18\release\schema.sql
mysql -u <maintainer_user> -p toolshare_week18 < infoman1\week18\release\seed.sql
mysql -u <maintainer_user> -p toolshare_week18 < infoman1\week18\release\views.sql
```

Review `release/access_control.sql`, make a private copy outside the
repository, replace placeholder passwords with different locally generated
values, then run that copy against MySQL. Check existing accounts before
creating them again. `execution-order.txt` summarizes the release sequence.
Neither SQL imports dump MySQL system schemas nor drops existing project data.

The app's `DB_URL`, `DB_USERNAME`, and `DB_PASSWORD` must point to the
`toolshare_week18` database and `toolshare_app_week18` identity. Do not reveal
values in recordings or source control. The runtime identity has table-scoped
CRUD only for tools and borrowings, lookup reads, and app-user read. The
separate report identity is read-only. App-user provisioning temporarily
requires INSERT/UPDATE, which must be revoked immediately afterward. Verify
with `SHOW GRANTS` after reconnecting.

## Deterministic backup procedure

Provision distinct, scoped backup and restore users as an authorized MySQL
maintainer. Do not give backup administration to the application user.
Freeze schema DDL for the duration; `--single-transaction` only gives a
consistent snapshot for transactional tables and does not protect concurrent
DDL. Use an interactive `-p` prompt, never a password argument:

```text
mysqldump -u <backup_user> -p --single-transaction --no-tablespaces toolshare_week18 > toolshare_week18_backup.sql
```

Do not pass `--databases`; inspect the export before import to confirm it has
no `CREATE DATABASE` or `USE` targeting the source. Review view definitions
and any emitted DEFINER. If a source-specific DEFINER exists, have an
authorized maintainer resolve it; do not embed administrator credentials or
silently assume portability.

Create a separate empty target first:

```sql
CREATE DATABASE toolshare_week18_restore
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
```

Then restore with a separately provisioned scoped identity:

```text
mysql -u <restore_user> -p toolshare_week18_restore < toolshare_week18_backup.sql
```

Provision target application/report accounts separately from the sanitized
template, scoped to `toolshare_week18_restore`; account grants are not in an
ordinary database dump. Verify source and target names with
`SELECT DATABASE(), USER(), CURRENT_USER();`. Compare table counts, selected
seed/business rows, each view's output, constraints, app grants and report
read-only denial. Configure a separate app process with a target-only
`DB_URL`, start it, and perform a read/write smoke flow. Preserve the source
database untouched and record exact output in `evidence/`.

## App build, run, and acceptance

Follow [`docs/week18/setup.md`](../../docs/week18/setup.md) to build the
packaged application (`mvn clean package -DskipTests`), provision reader/manager
accounts, start the app, and exercise the acceptance workflows against the
final DB. For integration tests, use a separate `toolshare_week18_test`
database with the same schema and seed, and the restricted
`release/test_access_control.sql` identity; run `mvn clean verify` only after
the test database environment is configured.

Do not mark setup or restore verified until another person or a fresh checkout
has followed these steps literally and the evidence has been saved. Current
workspace status is **not yet restored or live-DB verified**.
