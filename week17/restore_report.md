# INFOMAN1 Week 17 Backup and Restore Report

## Execution status

**Status: NOT EXECUTED in this workspace.** This report records the release
plan and verification commands but does not claim a successful backup/restore.

## Source and target

- Planned source: `toolshare_week17` (new Week 17 release database).
- Planned target: `toolshare_week17_restore_check` (must be created empty and
  must not be the source).
- MySQL client and `mysqldump` observed in this workspace: 26.7.0.
- Server version: not obtained.
- Credentials: omitted. No database secrets were present in the process
  environment; passwordless `root` authentication was denied.
- Database names: source/target are the release identifiers above; their
  existence and contents were not verified.

## Planned commands

Run in `cmd.exe` from the repository root and use interactive `-p` prompts.
Freeze DDL first. Do not add `--databases`, which can include a source database
selection in the dump.

To make a sanitized sample backup specifically from the submitted fictional
seed, first create a separate empty `toolshare_week17_backup_demo` database,
then execute `release/schema.sql`, `release/seed.sql`, and `release/views.sql`
in that order. Do not provision `app_user` accounts in this demo database.
Use a locally authorized backup identity with the needed read-only export
privileges and run:

```text
mysqldump -u <backup_user> -p --single-transaction --no-tablespaces toolshare_week17_backup_demo > backup.sql
```

This output contains the schema, views, and fictional seed rows. Inspect
`backup.sql` for source-specific `CREATE DATABASE`/`USE`, real data,
credentials, and view DEFINER clauses before restoration. Create a distinct
empty target before importing:

```text
mysql -u <restore_user> -p -e "CREATE DATABASE toolshare_week17_restore_check CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci"
mysql -u <restore_user> -p toolshare_week17_restore_check < backup.sql
```

Provision runtime and reporting grants separately from
`release/access_control.sql`, adjusted to the restore target. Do not expect
database grants to be carried by a normal application database dump.

## Checks to execute and record

The expected row counts below are derived from the submitted synthetic
`release/seed.sql`; they are not observed database counts.

| Object | Expected seed rows (unverified) |
|---|---:|
| `storage_location` | 3 |
| `member` | 3 |
| `certification` | 2 |
| `tool` | 3 |
| `borrowing` | 1 |
| `member_certification` | 1 |
| `tool_requirement` | 1 |
| `app_user` | 0 before local login provisioning |

After import, capture actual counts from both source and target. Compare
representative rows (tool IDs 1701–1703, member IDs 1701–1703, and borrowing
1701), run `SELECT * FROM vw_tool_inventory ORDER BY tool_id`, and check
`vw_borrowing_details`. Use `SHOW CREATE VIEW` to verify there is no
source-specific administrator definer. Confirm all foreign-key constraints
exist and a child row cannot reference a missing parent; confirm invalid return
dates are rejected. Reconnect as the app identity and reporting identity,
capture `CURRENT_USER()` and `SHOW GRANTS`, confirm report reads succeed and
writes fail, then run a browser/API read and disposable borrowing workflow
with `DB_URL` pointed only at the restore target.

## Result record

| Verification | Actual result |
|---|---|
| Backup produced and inspected | Not run |
| Restore into different empty target | Not run |
| Table counts and selected rows | Not run |
| View/report results and DEFINER inspection | Not run |
| Constraint checks | Not run |
| Runtime/report grants on target | Not run |
| Application workflow against target | Not run |

To complete this evidence, fill in server/client versions, actual names,
redacted command outcomes, output counts, selected row values, constraint
results, grants, application connection evidence, tester, and date. Do not
replace a failed test with an expected result or include passwords in the
report. The synthetic rows can be regenerated from `release/schema.sql`,
`release/seed.sql`, and `release/views.sql` if no working project data is
available.
