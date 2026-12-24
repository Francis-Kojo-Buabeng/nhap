---
title: "Task 4: Seed script"
status: todo
owner: D1
weeks: 4
---

# Task 4: Seed script

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 1 (seeded dataset); section 5 (schema, all collections)

## Prompt

Write an admin seed script in tools/seed/ (Firebase Admin SDK, run on a team laptop, never part of the app) that loads the Ghana demo dataset. The app's own rules block these writes, so it cannot run from the app. Keep facilities, knowledge packs and emergency numbers as JSON in assets/data/, and have the script read those files so the app and Firestore share one source. Include: at least 6 facilities (Prestea Government Hospital, KNUST Hospital, Effia Nkwanta Regional Hospital and some CHPS compounds) with distinct photoUrl, opening hours, capabilities, plain-English departments, service schedules with real hours, clinicians with a plain-English roleTitle (use "Dr." only for doctors), shifts for the current month and the next two, worked out from the run date, using the 8 codes (include days with zero physicians), knowledge packs with kind, sortOrder, step titles, warningText, sources and keywords (never invent medical advice: use the approved design text, and list the guides that still need text, sources or clinical review; cover every topic in the old app: high blood pressure, diabetes, asthma, arthritis, burns, sprains, and its emergency procedure, mental health, infectious disease, allergy and climate guides; audioAssets for en and tw only; never invent audio, list missing files), some demo reviews, and 5 to 8 demo referrals for a test patient. Create the one shared department list first, in plain English, and take every department name from it. As well as the departments in the designs, cover those in the old app: dental care, pharmacy, laboratory, operating theatre, newborn intensive care, and the children's, men's and women's wards. All of it is invented: say so in the script's own notes, but never in text the app shows. Spell-check all text. It must use the emulator by default and refuse a real project unless a clear flag is given. Never commit a service account key. Add a command that removes one test user's leftover data, including referrals.

## Done when

Seeding the emulator gives a complete dataset, and a rules test confirms the test patient can read only their own referrals.
