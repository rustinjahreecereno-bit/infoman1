# INFOMAN1 Week 17 UAT Record

**Release:** shared ToolShare `week17`, schema revision 1.
**Evidence cutoff:** 2026-12-11.
**Week 17 clean-database tester/date:** pending; no fresh Week 17 UAT run is
claimed.

| # | Scenario | Actual evidence/outcome | Week 17 result |
|---|---|---|---|
| 1 | Create/read a tool as manager, then read as authorized user | Week 16 manager-create and inventory browser evidence; prior security API test confirms reader read succeeds. | Inherited PASS; re-run on Week 17 database. |
| 2 | Update a tool and verify saved values after reload | Week 16 browser update evidence `docs/week16/evidence/04_manager_update.png`. | Inherited PASS; Week 17 re-run pending. |
| 3 | Attempt deletion of a tool with borrowing history | Week 16 delete-policy browser evidence and service business-rule test pass; referenced history is preserved. | Inherited PASS; Week 17 re-run pending. |
| 4 | Run joined report and test filter/pagination | SQL defines `vw_tool_inventory`; no live query or Week 17 application report result is available. | NOT RUN. |
| 5 | Complete borrowing and force transaction failure to verify rollback | Week 16 MySQL integration tests report 2 passed; forced failure left no borrowing and restored availability. | Inherited PASS; Week 17 re-run pending. |
| 6 | Sign out, restart the packaged application, and confirm persisted rows | Week 15 logout test and Week 16 browser reload persistence are prior evidence; no Week 17 packaged restart was run. | PARTIAL inherited evidence; restart NOT RUN. |

The Week 16 test report and screenshots are inherited evidence, not proof of
the Week 17 SQL install or restore. Consult
[`docs/week17/uat.md`](../../docs/week17/uat.md) for the application-wide
scenario status. Update this report only with dated test observations and
attach redacted evidence after executing the Week 17 rehearsal.

Known release limitations: clean database install, restore, joined report
execution, least-privilege login, and packaged restart still need execution
and evidence. No real users, passwords, or personal data belong in the test
data.
