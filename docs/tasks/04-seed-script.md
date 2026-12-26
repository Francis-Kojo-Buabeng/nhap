---
title: "Task 4: Seed script"
status: in-progress
owner: D1
weeks: 4
---

# Task 4: Seed script

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 1 (seeded dataset); section 5 (schema, all collections)

## How this task is split

Two parts, each on its own branch with its own review. Task 5 can start once 4a is merged.

- **4a, shared data:** the files in `assets/data/`, and Dart tests that load them through the app's models.
- **4b, script:** `tools/seed/`, its own data, the command that removes a test user, and the emulator tests.

## Prompt, part 4a

Create the one shared department list first, in plain English, in `assets/data/departments.json`, and take every department name from it. As well as the departments in the designs, cover those in the old app: dental care, pharmacy, laboratory, operating theatre, newborn intensive care, and the children's, men's and women's wards.

Then create `facilities.json`, `knowledge_packs.json` and `emergency_numbers.json` in `assets/data/`, so the app and Firestore share one source. Include at least 6 facilities (Prestea Government Hospital, KNUST Hospital, Effia Nkwanta Regional Hospital and some CHPS compounds) with a distinct photoUrl, opening hours, capabilities and departments. Guides have kind, sortOrder, step titles, warningText, sources and keywords.

Never invent medical advice. Use the approved design text. Where the designs have only a placeholder, write short steps from a trusted public source and name that source in the guide (team decision for the prototype). List every open clinical question, audio file and photo in [CONTENT_GAPS.md](../CONTENT_GAPS.md). Never invent audio. A guide lists an audio file (en and tw only) only when the file exists.

All facility data is invented: say so in the docs, but never in text the app shows. Spell-check all text.

## Prompt, part 4b

Write an admin seed script in `tools/seed/` (Firebase Admin SDK, run on a team laptop, never part of the app). The app's own rules block these writes, so it cannot run from the app. It reads the files from part 4a and adds its own: service schedules with real hours, clinicians with a plain-English roleTitle (use "Dr." only for doctors), some reviews, and 5 to 8 referrals for a test patient. Follow the [NHIA benefits page](https://www.nhis.gov.gh/benefits) for nhisCovered: outpatient, maternity, emergency, basic dental care and eye tests are covered; items on its exclusion list, such as medical examinations for work or school, are not. Each facility's averageRating and reviewCount must match its seeded reviews.

Work out shifts for the current month and the next two from the run date, using the 8 codes, and include days with zero physicians. Use fixed document IDs, so the script is safe to run again. Say in its README that it must be run again before each later demo and the usability study, because the rosters cover only three months.

It must use the emulator by default and refuse a real project unless a clear flag is given. Never commit a service account key. Add a command that removes one test user's leftover data, including referrals.

## Done when

- 4a: every shared file loads through the Dart models, and `flutter analyze` and `flutter test` pass.
- 4b, checked by emulator tests:
  - seeding gives the expected number of documents in each collection, and a second run changes no counts;
  - the seeded test patient can read only their own referrals;
  - a real project is refused without the flag;
  - removing a test user leaves nothing of theirs behind and touches nobody else's data.
- A second person has reviewed each part.
