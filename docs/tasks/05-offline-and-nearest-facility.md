---
title: "Task 5: Offline layer and nearest facility"
status: todo
owner: D1
weeks: 5 to 6
---

# Task 5: Offline layer and nearest facility

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 3B.1 (offline-first); section 5.2 (`facilities`)

## Prompt

Enable Firestore offline persistence. Implement FacilityRepository so facility reads are cache-first. Implement a Haversine calculator in core/utils and a use case that ranks cached facilities by distance from a given coordinate. Add unit tests with known distances, and a test that ranking works with no network (fake repository). Show a 'last updated' label from facility.updatedAt.

## Done when

Unit tests pass, and on a real phone in airplane mode the nearest-facility list still appears.
