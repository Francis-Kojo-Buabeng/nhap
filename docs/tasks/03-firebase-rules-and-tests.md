---
title: "Task 3: Firebase, rules v1 and emulator tests"
status: in-progress
owner: D1
weeks: 4
---

# Task 3: Firebase, rules v1 and emulator tests

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 5 (schema, all collections)

## Prompt

Set up the Firebase Local Emulator Suite for Firestore and Auth. Write firestore.rules following the Security rules section of CLAUDE.md, including referrals (read only when patientUid matches, no writes). Appointments are created as PENDING and patients may only cancel them. Patients can never change isBlockedByClinician. Patients may post only PATIENT messages, none in a blocked thread, and signed-in (not guest) patients may write a facility review under their own patientUid with rating 1 to 5. Write emulator tests: own data allowed, other user's data denied, writes to facilities/clinicians/knowledge_packs/app_config/referrals denied, invalid appointment status denied, creating or changing an appointment to CONFIRMED denied, cancelling your own appointment allowed, unblocking a thread denied, creating a thread that is not {patientUid}_{clinicianId} denied, editing a message denied, deleting your own data allowed and another user's denied, a second review of the same facility under another ID denied, guest review denied, rating outside 1 to 5 denied, message in a blocked thread denied. Add firestore.indexes.json entries for every planned query that needs one (single-field queries do not), including referrals by patientUid and createdAt descending.

## Done when

All rules tests pass in the emulator, including the denied cases.
