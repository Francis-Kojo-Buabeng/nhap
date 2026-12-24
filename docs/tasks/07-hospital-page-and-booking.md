---
title: "Task 7: Hospital page, shifts and booking guard"
status: todo
owner: D2 then D3
weeks: 6 to 10
---

# Task 7: Hospital page, shifts and booking guard

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 3A.2 (services and shifts); section 3B.2 (zero-physician guard); section 4C (hospital page); sections 5.2 to 5.4 (`facilities`, `clinicians`, `appointments`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Services and hours](../design/Services%20and%20hours.png), `HospitalServices.dc.html`
  - [Doctors](../design/Doctors.png), `HospitalDoctors.dc.html`
  - [Doctor profile](../design/Doctor%20profile.png), `DoctorProfile.dc.html`
  - [Dr. Mark](../design/Dr.%20Mark.png), `DoctorMark.dc.html`
  - [Dr. Dzomeku](../design/Dr.%20Dzomeku.png), `DoctorDzomeku.dc.html`
  - [Shift calendar](../design/Shift%20calendar.png), `ShiftCalendar.dc.html`
  - [Department rosters](../design/Department%20rosters.png), `DepartmentRoster.dc.html`
  - [About and reviews](../design/About%20and%20reviews.png), `HospitalAbout.dc.html`
  - [Written reviews](../design/Written%20reviews.png), `Reviews.dc.html`
  - [Choose a doctor](../design/Choose%20a%20doctor.png), `BookStart.dc.html`
  - [Pick date and time](../design/Pick%20date%20and%20time.png), `BookDate.dc.html`
  - [Confirm booking](../design/Confirm%20booking.png), `BookConfirm.dc.html`
  - [Request sent](../design/Request%20sent.png), `BookSent.dc.html`

## Prompt

Build the unified hospital page with four tabs per the architecture file. Services and Hours grouped by day with real times and status. Doctors and Shifts showing 'On duty today' first, plus the monthly calendar with the red zero-physician warning and the department rosters. About and Reviews with the full description and written reviews; work out the average rating from the reviews on the device. Build the three-step booking flow: department or doctor, date and slot (dates with zero physicians blocked), confirm with estimated co-pay. Put the roster-check logic in a pure Dart class with unit tests for every day type in the seed data.

## Done when

A test tries every zero-physician day in the seed and none can be booked.
