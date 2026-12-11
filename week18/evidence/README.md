# INFOMAN1 Week 18 Evidence Index

## Present artifacts

- SQL schema, fictional seed, views, grants, test grants, savepoint demo, and
  execution order: [`../release/`](../release/)
- Automated build/focused test outcomes and current environment constraints:
  [`../test_matrix.md`](../test_matrix.md)

## Evidence still required

Capture dated, redacted output for:

1. Clean install of schema/seed/views and validation by the running application.
2. Both resources' CRUD and persisted MySQL rows; invalid, duplicate, and
   delete-policy behavior.
3. Actual view results and visible base-row change.
4. Successful app transaction and forced post-write rollback.
5. SQL savepoint output before partial rollback, after partial rollback, and
   after full rollback.
6. Runtime identity allowed/denied operations, report reads/write denial, and
   privilege revoke/reconnect verification.
7. Backup inspection, separate target restore, counts/rows/views/constraints,
   target grants, and restore-target-only app smoke flow.
8. Full test command/exit code and signed-out video/timestamp evidence.

Never include passwords, hashes, session cookies, CSRF values, personal data,
or screenshots from the original DB when claiming a restore-target result.
