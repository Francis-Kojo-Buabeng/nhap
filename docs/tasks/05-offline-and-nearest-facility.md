---
title: "Task 5: Offline layer and nearest facility"
status: in-progress
owner: D1
weeks: 5 to 6
---

# Task 5: Offline layer and nearest facility

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 3B.1 (offline-first); section 5.2 (`facilities`)

## Prompt

Confirm Firestore offline persistence is on (it is the default on Android and iOS). Implement FacilityRepository so facility reads are cache-first: ask for the cache explicitly, because a normal read tries the server first. On a first launch with no internet, read the bundled facilities, guides and emergency numbers from assets/data/, and switch to Firestore data when it is newer. If GPS is slow or refused, use the last known position or let the person choose a district. Implement a Haversine calculator in core/utils and a use case that ranks cached facilities by distance from a given coordinate. Add unit tests with known distances, and a test that ranking works with no network (fake repository), and that an empty cache falls back to the bundled data. Show a 'last updated' label from facility.updatedAt.

## Done when

Unit tests pass, and on a real phone the nearest-facility list appears in airplane mode, including on the first launch after a fresh install.
