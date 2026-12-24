---
title: "Task 3: Firebase, rules v1 and emulator tests"
status: todo
owner: D1
weeks: 4
---

# Task 3: Firebase, rules v1 and emulator tests

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 5 (schema, all collections)

## Prompt

Set up the Firebase Local Emulator Suite for Firestore and Auth. Write firestore.rules following the Security rules section of CLAUDE.md, including referrals (read only when patientUid matches, no writes). Patients may post only PATIENT messages, none in a blocked thread, and signed-in (not guest) patients may write a facility review under their own patientUid with rating 1 to 5. Write emulator tests: own data allowed, other user's data denied, writes to facilities/clinicians/knowledge_packs/referrals denied, invalid appointment status denied, guest review denied, rating outside 1 to 5 denied, message in a blocked thread denied. Add firestore.indexes.json entries for every query we plan (including referrals by patientUid and createdAt descending).

## Done when

All rules tests pass in the emulator, including the denied cases.
