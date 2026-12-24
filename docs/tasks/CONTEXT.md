# Tasks: how to run one build task

One job: take one task from `todo` to `done`. One task per branch, one fresh assistant session per task.

## Inputs

- This run: the one task file you are working on, plus the architecture sections and screens it lists.
- Every run: `CLAUDE.md` at the repo root. Claude Code loads it by itself; any other agent must read it first.
- Every task with a screen: [the design guide](../design/README.md). It links the live design source and says how to read it.

Do NOT load: other task files, the whole architecture file when the task names sections, or screens the task does not list.

If sources disagree on looks, `docs/design/` and the colours in `CLAUDE.md` win. Section 4A of the architecture file still has older colours.

## Process

1. Pick the task from the [build plan](../BUILD_PLAN.md). If it has a "Before starting" section, finish that first.
2. Create a branch and set the task's `status:` to `in-progress`.
3. Follow the task's Prompt. For any task with a screen, open both the image and the source file of each screen it lists, and match them.
4. Run the checks under Testing and "done" in `CLAUDE.md`, then the task's own "Done when".
5. Review the diff and commit. In a separate session, run the review prompt below.
6. A second person reviews before merge. Set `status: done` only when the check passes.

Status words: `todo`, `in-progress`, `done`.

New task: copy [_template.md](_template.md) and add a row to the build plan.

## Outputs

The code and tests go in `lib/`, `test/` and `firebase/`, never in this folder. Only the task's status line changes here.

## Check

A second person confirms the task's "Done when" is true and has read the diff.

Review prompt, in a separate session before merging:

> Review this diff against CLAUDE.md and docs/source/architecture_and_schema.txt. List: rule violations, schema mismatches, missing tests, queries without indexes, unbounded listeners, and anything that would fail offline. Do not rewrite the code.
