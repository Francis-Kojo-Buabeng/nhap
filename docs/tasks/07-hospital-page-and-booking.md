---
title: "Task 7: Hospital page, shifts and booking guard"
status: in-progress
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
  - [Waiting to send](../design/Waiting%20to%20send.png), `WaitingToSend.dc.html`
  - [Roster not published](../design/Roster%20not%20published.png), `RosterNotPublished.dc.html`
  - [Health information consent](../design/Health%20information%20consent.png), `HealthConsent.dc.html`
  - [Services, not saved offline](../design/Services,%20not%20saved%20offline.png), `HospitalServicesOffline.dc.html`
  - [Doctors, not saved offline](../design/Doctors,%20not%20saved%20offline.png), `HospitalDoctorsOffline.dc.html`
  - Dr. Mark: [date](../design/Pick%20date%20and%20time,%20Dr.%20Mark.png), `BookDateMark.dc.html`; [confirm](../design/Confirm%20booking,%20Dr.%20Mark.png), `BookConfirmMark.dc.html`; [sent](../design/Request%20sent,%20Dr.%20Mark.png), `BookSentMark.dc.html`
  - Any available doctor: [date](../design/Pick%20date%20and%20time,%20any%20doctor.png), `BookDateAny.dc.html`; [confirm](../design/Confirm%20booking,%20any%20doctor.png), `BookConfirmAny.dc.html`; [sent](../design/Request%20sent,%20any%20doctor.png), `BookSentAny.dc.html`

The Dr. Mark and "any available doctor" screens are examples of the same booking screens with other data. Build each screen once.

## Behaviour the design does not show

- Nothing in the design opens "Waiting to send" or "Roster not published", so build the triggers: a request sent offline, and a month with no roster.
- Show the consent screen once, after sign-in and before the first booking or doctor chat.
- On a first launch with no internet, services and doctors are not on the phone. Show the "not saved on this phone yet" screens, and keep Call desk working.
- "None" in a roster means no doctor is on duty that day. It is worked out, not a ninth shift code, and the key must explain it.
- Task 9 reuses the same consent screen. "I agree" continues what the person was doing. "Not now" sends and saves nothing.

Task 6b left stand-ins to replace: `HospitalScreen` in `lib/features/hospital/` and `BookingHoldingScreen` in `lib/features/coming_soon/`. Keep their routes. Doctor cards (`lib/features/home/doctor_card.dart`) open the hospital page until the doctor profile exists. `RosterRepository` is already implemented.

## Prompt

Build the unified hospital page with four tabs per the architecture file. Services and Hours grouped by day with real times and status. Doctors and Shifts showing 'On duty today' first, with each person's roleTitle, plus the monthly calendar with the red zero-physician warning and the department rosters. About and Reviews with the full description and written reviews; work out the average rating from the reviews on the device. Build the three-step booking flow: department or doctor, date and slot (dates with zero physicians blocked), confirm with "NHIS covered" or "Not covered by NHIS, estimated cost". A booking is a request: save it as PENDING, show "Waiting to send" while offline, and never say it is confirmed. A month with no roster shows "Roster not published yet". Reason for visit is optional. Ask for consent before the first booking. Put the roster-check logic in a pure Dart class with unit tests for every day type in the seed data.

## Done when

A test tries every zero-physician day in the seed and none can be booked.
