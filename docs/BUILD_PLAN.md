# Build plan: the index of tasks

One file per task, in [tasks/](tasks/). How to run one, from start to review: [tasks/CONTEXT.md](tasks/CONTEXT.md).

Status lives only in each task file. To see all of it, run `git grep "^status:" -- "docs/tasks/[0-9]*"` from the repo root.

Owner letters follow the team split: D1 = Firebase, seed, SOS and offline; D2 = design system, shell, hospital page; D3 = auth, booking, My Care, chat, profile, referrals UI.

Target weeks come from the proposal schedule.

| Task | What | Owner | Weeks |
|---|---|---|---|
| 1 | [Scaffold and CI](tasks/01-scaffold-and-ci.md) | all | 3 |
| 2 | [Domain contracts](tasks/02-domain-contracts.md) | D1 + D3 together | 3 to 4 |
| 3 | [Firebase, rules v1 and emulator tests](tasks/03-firebase-rules-and-tests.md) | D1 | 4 |
| 4 | [Seed script](tasks/04-seed-script.md) | D1 | 4 |
| 5 | [Offline layer and nearest facility](tasks/05-offline-and-nearest-facility.md) | D1 | 5 to 6 |
| 6 | [SOS tab with bundled map](tasks/06-sos-tab.md) | D1 | 6 to 8 |
| 6b | [Home and first-run screens](tasks/06b-home-and-first-run.md) | D2 | 5 to 7 |
| 7 | [Hospital page, shifts and booking guard](tasks/07-hospital-page-and-booking.md) | D2 then D3 | 6 to 10 |
| 8 | [Guest to account](tasks/08-guest-to-account.md) | D3 | 8 to 9 |
| 9 | [Message Doctor](tasks/09-message-doctor.md) | D3 | 9 to 11 |
| 9b | [My Care appointments](tasks/09b-my-care-appointments.md) | D3 | 9 to 10 |
| 10 | [Referrals, read-only](tasks/10-referrals-read-only.md) | D3 with D1 rules | 10 to 11 |
| 10b | [Community forum](tasks/10b-community-forum.md) | to be agreed | required, after the core tasks |
| 11 | [Quota test](tasks/11-quota-test.md) | to be agreed | 11 to 14 |
| 12 | [Sync test](tasks/12-sync-test.md) | to be agreed | 11 to 14 |
| 13 | [Speed test](tasks/13-speed-test.md) | to be agreed | 11 to 14 |
| 14 | [Release](tasks/14-release.md) | to be agreed | 11 to 14 |

Tasks 11 to 13 produce the evidence for Table 4 in the proposal. The usability study (about 20 participants) and baseline timings on the current NHAP app are done by people, not by the assistant.
