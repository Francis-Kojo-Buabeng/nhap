# docs/

| Path | What it is |
|---|---|
| `source/NHAP_Project_Proposal.md` | The project proposal. Not submitted yet. Keep it in step with the architecture file. |
| `source/architecture_and_schema.txt` | Architecture, Firestore schema (including `referrals`), folder structure, team split. **Source of truth for the code.** |
| `source/evaluation.txt` | The 22-screen audit findings and suggestions. |
| `source/research_report.txt` | Research summary and screen teardown. |
| `ICM_GUIDE.md` | **New to the project? Start here.** Explains how the tasks and docs are organised. |
| `BUILD_PLAN.md` | Index of the ordered build tasks, with owners and weeks. |
| `tasks/` | One file per task: status, what to read, prompt and definition of done. `tasks/CONTEXT.md` says how to run one. |
| `DEPLOYMENT.md` | What must change before real patients use the app, including the move to the paid Firebase plan. |
| `CONTENT_GAPS.md` | What came from public sources and must be checked, plus the audio and photos still to supply. |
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
  tools/
    seed/                    # admin seed script, never part of the app
    tiles/                   # makes the bundled map tiles
  assets/
    data/                    # departments, facilities, guides and emergency numbers for a first launch offline
    tiles/                   # bundled regional map tiles
    audio/                   # first-aid audio, English and Twi
  .github/workflows/ci.yml   # analyze + test on every push
```

## ai-use-log.md format

```
2026-12-22 | Dev 1 | Claude Code | Generated Referral model and ReferralRepository | Reviewed, added 2 tests, fixed null handling
```

Keep it honest and short. It supports the disclosure your university may require.
