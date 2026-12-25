---
title: "Task 2: Domain contracts"
status: in-progress
owner: D1 + D3 together
weeks: 3 to 4
---

# Task 2: Domain contracts

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 5 (schema, all collections); section 6 (`domain/` layout)

## Prompt

From section 5 of the architecture file, generate immutable Dart models with fromMap/toMap for Facility, ServiceSchedule, Clinician, MonthShiftRoster, Appointment, ConsultationThread, ChatMessage, KnowledgePack, Referral and EmergencyNumber. Then write abstract repository interfaces: FacilityRepository, RosterRepository, BookingRepository, ConsultationRepository, EmergencyRepository, AuthRepository, ProfileRepository, AccountDeletionRepository, ReferralRepository. Field names must match the schema exactly. Add round-trip unit tests for every model.

## Done when

All three developers have read and approved the interfaces. After this, work can run in parallel.
