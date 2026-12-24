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

Write lib/data/seed/firestore_seeder.dart that loads the Ghana demo dataset: at least 6 facilities (Prestea Government Hospital, KNUST Hospital, Effia Nkwanta Regional Hospital and some CHPS compounds) with distinct photoUrl, plain-English departments, service schedules with real hours, clinicians, one month of shifts using the 8 codes (include days with zero physicians), knowledge packs (audioAssets for en and tw only; never invent audio, list missing files), some demo reviews, and 5 to 8 demo referrals for a test patient. Mark everything as demo data. Spell-check all text. It must run against the emulator.

## Done when

Seeding the emulator gives a complete dataset, and a rules test confirms the test patient can read only their own referrals.
