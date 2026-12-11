# INFOMAN1 Week 17 Checkpoint

## Repository and shared release

- Repository: `https://github.com/rustinjahreecereno-bit/webdev2`
- Application branch: `week17`
- Course project: ToolShare, shared WEBDEV2/INFOMAN1 database release
- Database: `toolshare_week17`, revision 1
- Canonical schema, seed, views, access control, and order:
  [`release/`](release/)
- WEBDEV2 setup/API/UAT:
  [`docs/week17/`](../../docs/week17/)
- Application repository path: root of `rustinjahreecereno-bit/webdev2`

## Requirement matrix

| Requirement | Status | Evidence |
|---|---|---|
| Reviewed schema matches application mappings | Prepared | `release/schema.sql`; current JPA entities; application uses schema validation. |
| Fictional seed and views | Prepared | `release/seed.sql`, `release/views.sql`; no account credentials in seed. |
| Sanitized restricted grants | Prepared, unverified | `release/access_control.sql`; use temporary `app_user` writes only for provisioning, then revoke and capture grants. |
| Clean setup and execution order | Documented | `setup.md`, `release/execution-order.txt`, `docs/week17/setup.md`. |
| Backup into a different empty target | Not executed | `restore_report.md` contains steps and explicit pending result table. |
| Counts, sample rows, view and constraint checks | Not executed | Fill report with actual output after restore. |
| App connection and workflow on restored target | Not executed | Requires local credentials and successful packaged build. |
| Five UAT cases | Documented, inherited evidence distinguished | `uat.md` and `docs/week17/uat.md`. |
| Week 18 final walkthrough outline | Drafted | `docs/week17/checkpoint.md` and `docs/week17/lecture.md`. |

Maven 3.9.16 successfully packaged the application with tests skipped, and the
three focused business-rule tests passed. The wrapper itself did not launch.
The MySQL port is reachable but no database credentials were configured and
passwordless administrative access was denied. Restore, startup, and target
application acceptance remain open. Preserve Week 16 evidence; do not
overwrite or relabel it as Week 17.

## Draft Week 18 recording sequence

Show requirements and ERD/normalization; explain shared schema ownership; demo
CRUD and delete protection; execute the joined view; show successful borrowing
and rollback after controlled failure; inspect least-privilege grants; and
finish with the distinct restore target's counts, rows, views, constraints,
and application connection. Pin the final commit and use synthetic data only.
