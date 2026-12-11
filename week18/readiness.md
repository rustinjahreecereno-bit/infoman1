# INFOMAN1 Week 18 Readiness Audit

This administrative readiness audit is separate from the final examination
score.

## Required-file manifest

| Requirement | Location | Status |
|---|---|---|
| Submission/index | [`submission.md`](submission.md) | Present; video and contributor details pending |
| Lecture rationale | [`lecture.md`](lecture.md) | Present; individual declaration still required |
| Setup and safe restore procedure | [`setup.md`](setup.md) | Present; live rehearsal pending |
| Acceptance/test matrix | [`test_matrix.md`](test_matrix.md) | Present; live scenarios pending |
| Schema, seed, views, grants, savepoint | [`release/`](release/) | Present; SQL authored, not executed |
| Evidence directory | [`evidence/`](evidence/) | Index present; runtime evidence pending |
| App source/release revision | Repo root, [`finals`](https://github.com/rustinjahreecereno-bit/webdev2/tree/finals) | Pushed at `c47187d`; assessor access not independently verified |

## Readiness checklist

- [x] `finals` branch pushed to `origin`.
- [ ] Assessor can open repository and the `finals` branch without personal-account access.
- [ ] INFOMAN1 folder and shared application paths are accessible.
- [ ] SQL objects install in listed order on a clean new database.
- [ ] Runtime/report identities and effective grants verified after reconnect.
- [ ] Test data is fictional; no credentials, hashes, real user records, or tokens submitted.
- [ ] Backup/restore is rehearsed to an explicitly separate target.
- [ ] Restored app is configured only to target and completes smoke test.
- [ ] Final unlisted video plays while signed out; audio and on-screen text are clear.
- [ ] Actual timestamps cover every required course chapter.
- [ ] Contributor declaration and individual ownership are accurate.
- [ ] Known limitations and failed/unverified tests remain visible.

Video link, signed-out playback, audio/readability, repository permissions,
restore, and contributor declaration are all pending. Do not report this audit
as passed until checked.
