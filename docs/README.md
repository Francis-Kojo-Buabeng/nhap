# docs/

| Path | What it is |
|---|---|
| `source/NHAP_Project_Proposal.md` | The project proposal. **This is still the original version.** It does not yet contain the read-only referrals edits. Apply them (see "Proposal edits still to apply") before relying on it. |
| `source/architecture_and_schema.txt` | Architecture, Firestore schema (including `referrals`), folder structure, team split. **Source of truth for the code.** |
| `source/evaluation.txt` | The 22-screen audit findings and suggestions. |
| `source/research_report.txt` | Research summary and screen teardown. |
| `ICM_GUIDE.md` | **New to the project? Start here.** Explains how the tasks and docs are organised. |
| `BUILD_PLAN.md` | Index of the ordered build tasks, with owners and weeks. |
| `tasks/` | One file per task: status, what to read, prompt and definition of done. `tasks/CONTEXT.md` says how to run one. |
| `design/` | The approved screens. **Source of truth for how the app looks.** Building a screen? Read [design/README.md](design/README.md) first. |
| [Live design source](https://claude.ai/artifact/AshJST8WHxD7PQhirjEBf1) | The same screens with exact text, sizes and behaviour. |
| `design.md` | The design brief behind those screens. |
| `ai-use-log.md` | Create this. One line per significant AI-assisted change (see below). |

## Suggested repo layout

```
nhap/
  CLAUDE.md                  # rules the assistant reads every session
  docs/                      # this folder
  lib/                       # see architecture_and_schema.txt, section 6
  test/                      # unit tests
  firebase/
    firestore.rules
    firestore.indexes.json
    emulator_tests/          # rules tests
  assets/
    tiles/                   # bundled regional map tiles
    audio/                   # first-aid audio, English and Twi
  .github/workflows/ci.yml   # analyze + test on every push
```

## ai-use-log.md format

```
2026-12-22 | Dev 1 | Claude Code | Generated Referral model and ReferralRepository | Reviewed, added 2 tests, fixed null handling
```

Keep it honest and short. It supports the disclosure your university may require.

## Proposal edits still to apply

Objective 5, scope (covers and does not cover), Table 1 row 12, Table 2 (My Care row plus Referrals row), Table 3 (Referrals row), project limitations, Stages 2, 4 and 5, Table 4 (two new rows), functional requirements (View my referrals), stakeholders (Doctor row), Table 5 (`referrals`), team roles, WBS 4.4 and deliverables. Exact wording was given earlier in the chat.
