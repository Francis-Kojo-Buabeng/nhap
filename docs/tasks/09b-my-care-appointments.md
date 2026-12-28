---
title: "Task 9b: My Care appointments"
status: todo
owner: D3
weeks: 9 to 10
---

# Task 9b: My Care appointments

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 4B.3 (My Care); section 5.4 (`appointments`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Visits](../design/Visits.png), `MyCare.dc.html`
  - [No visits yet](../design/No%20visits%20yet.png), `MyCareEmpty.dc.html`
  - [Cancel visit sheet](../design/Cancel%20visit%20sheet.png), `CancelVisit.dc.html`
  - [Visit cancelled](../design/Visit%20cancelled.png), `MyCareCancelled.dc.html`

`FirestoreBookingRepository` is built (Task 7), with `watchAppointments` and `cancelBooking`. The booking screens already say "Check My Care for updates" and open this tab.

## Prompt

Build the Appointments segment of My Care: upcoming and past visits with status, NHIS cover or estimated cost, and booking reference, read through BookingRepository with a limit. Show "Waiting to send" until the server has the booking, and let the patient cancel.

## Done when

A new booking appears in the list, including when made offline.
