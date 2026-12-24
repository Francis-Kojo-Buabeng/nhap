# ICM guide: how this repo is organised, for newcomers

Read this once, in about five minutes. It is for people. Claude does not need it to do a task.

## The idea in one minute

ICM stands for Interpretable Context Methodology. It means **using folders and plain text files to tell an AI assistant what to do**, instead of explaining everything in chat each time.

An assistant starts each new session without your earlier chat. If you give it too little, it guesses. If you give it every document, the important parts get lost. ICM's answer is to put each job in its own small file, and have that file say exactly what to read, what to build and how to check it.

Think of a hospital. The front desk sends you to the right department, the department has its own procedure, and your folder shows what has been done so far. Nobody reads every folder in the building to treat one patient.

## ICM does not touch the app

ICM organises **how we work**. It is not part of the NHAP app: it is not a package, it adds no code, and patients never see it. If you deleted `docs/tasks/`, the app would still build and run.

We used ICM only for the build plan. The Flutter folders (`lib/`, `test/`, `android/`, `ios/`, `assets/`) already have a structure that Flutter and our architecture need, so they stayed where they were.

## Which file does what

| File | Hospital version | What it is for |
|---|---|---|
| [CLAUDE.md](../CLAUDE.md) | Front desk and house rules | Rules for every task, and where to go next. Claude Code reads it automatically. |
| [BUILD_PLAN.md](BUILD_PLAN.md) | Department directory | The list of all 17 tasks, with owners and weeks. |
| [tasks/CONTEXT.md](tasks/CONTEXT.md) | Standard procedure | The steps for running any task, from start to review. |
| `tasks/02-domain-contracts.md` and the others | One patient's folder | One task: its status, what to read, the prompt and the "Done when" check. |
| [tasks/_template.md](tasks/_template.md) | Blank form | Copy it to add a new task. |
| `source/` and `design/` | Reference library | The architecture, proposal and approved screens. Tasks point to the parts they need. |
| [design/README.md](design/README.md) | Guide to the library | Links the live design source and says how to use it with the PNGs. |

## How Claude finds its way

When you type "Do task 2", this should happen:

```
CLAUDE.md                          the rules, and "building a task? go to docs/tasks/"
   |
docs/tasks/CONTEXT.md              how any task is run
   |
docs/tasks/02-domain-contracts.md  this task: read sections 5 and 6, build this, check that
   |
architecture file, sections 5 and 6 only
   |
code in lib/domain/ and tests in test/
```

It should not open the forum task, the SOS screens or the whole proposal, because Task 2 does not need them.

## Doing a task, step by step

Using Task 2 as the example:

1. **Open the task file** and read it yourself first. It is short.
2. **Start a new Claude Code session** in the repo folder. A fresh session keeps old chat out of the way.
3. **Type:** `Do task 2. Follow docs/tasks/CONTEXT.md.`
4. **Let it work on a branch.** It should set the task to `status: in-progress`, then build.
5. **Read the changes.** Ask about anything you could not explain in the viva.
6. **Run the checks:** `flutter analyze`, `flutter test`, then the task's own "Done when".
7. **Commit,** then start another session and paste the review prompt from [tasks/CONTEXT.md](tasks/CONTEXT.md).
8. **Ask a teammate to review it.** After that, set `status: done` and merge.

## Things you can type

| You want to | Type this to Claude |
|---|---|
| Start a task | `Do task 5. Follow docs/tasks/CONTEXT.md.` |
| Understand a task first | `Explain task 7 in simple terms. Don't write any code.` |
| Continue unfinished work | `Continue task 6. Check the branch to see what is already done.` |
| See progress | `What is the status of all tasks?` |
| Add a task | `Add a new task for <what you need>, using docs/tasks/_template.md.` |

To see progress without Claude, run this from the repo root. It only finds files that have been committed or staged:

```
git grep "^status:" -- "docs/tasks/[0-9]*"
```

## When something changes

Each fact has one home. Change it there, and nowhere else.

| What changed | Edit |
|---|---|
| A rule for the whole app | `CLAUDE.md` |
| A database field or folder layout | `source/architecture_and_schema.txt` |
| How a screen looks | The image in `design/` |
| What a task should build, or its status | That task's file |
| A task's owner or weeks | That task's file **and** its row in `BUILD_PLAN.md` |
| The way we run tasks | `tasks/CONTEXT.md` |

Owner and weeks are the one exception: they are in two places so that the index is useful on its own.

## Common mistakes

- **Doing several tasks in one session.** The context gets crowded and the review gets hard. Do one at a time.
- **Marking a task done because the code exists.** It is done when its "Done when" is true. Some checks need a real phone in airplane mode.
- **Skipping "Before starting".** Tasks 9 and 10b have decisions or tests that must come first.
- **Putting code in `docs/tasks/`.** Code goes in `lib/`, `test/` and `firebase/`.
- **Assuming the files control Claude.** They guide it, but it can still make mistakes. The checks and the human review are there to catch them.

## Words you will see

| Word | Meaning here |
|---|---|
| Context | Everything the assistant has read in the current session |
| Contract | A file that says what a job reads, does, produces and how it is checked: `tasks/CONTEXT.md` plus the task file |
| Inputs | The files a task needs you to read |
| Check | The test a task must pass before the next one relies on it |
| Status | `todo`, `in-progress` or `done`, written at the top of each task file |

## If you are asked about it in the viva

> "We split the build into small tasks, each in its own file with its inputs, instructions and a completion check. That kept the AI assistant focused on the right documents, and a team member reviewed each result before it was merged."

Only say the last part if you really did the reviews. Keep `docs/ai-use-log.md` as you go, so you have a record to show. [README.md](README.md) has the format.

The method comes from Van Clief and McDermott, *Interpretable Context Methodology: Folder Structure as Agent Architecture*, [arXiv:2603.16021](https://arxiv.org/abs/2603.16021).

## Where to start

Open [Task 2: Domain contracts](tasks/02-domain-contracts.md). It is the first unfinished task, and the other developers' work depends on it.
