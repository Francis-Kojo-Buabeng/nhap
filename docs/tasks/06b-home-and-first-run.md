---
title: "Task 6b: Home and first-run screens"
status: in-progress
owner: D2
weeks: 5 to 7
---

# Task 6b: Home and first-run screens

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 2, rules 1 to 5; section 4B.1 (Home); section 5.2 (`facilities`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Splash](../design/Splash.png), `Splash.dc.html`
  - [Onboarding](../design/Onboarding.png), `Onboarding.dc.html`
  - [Welcome](../design/Welcome.png), `Welcome.dc.html`
  - [Home](../design/Home.png), `Main.dc.html`
  - [Home with no data](../design/Home%20with%20no%20data.png), `OfflineHome.dc.html`
  - [Hospital list](../design/Hospital%20list.png), `HospitalList.dc.html`
  - [Search results](../design/Search%20results.png), `SearchResults.dc.html`

## Prompt

Build the splash, the skippable 3-slide onboarding, the guest welcome screen, the Home tab (emergency banner, quick actions, nearby hospitals) and the hospital list with an NHIS filter, a star rating on each hospital, and search by name, town, district or region. Home search also finds doctors, through RosterRepository.searchClinicians, and shows hospitals and doctors under separate headings. Add a "Doctors near you" row from the nearest hospitals, and hide it when no doctors are saved. Work out "Open 24 hours" and "Closes 4:00 pm" from facility.openingHours in a pure Dart function with unit tests. Read hospitals through FacilityRepository, using a fake one until Task 5 is merged. Opening the app must not wait for sign-in or the network. Show the offline notice and 'last updated' labels.

## Done when

A new user can reach a hospital or SOS without an account, and Home still shows hospitals in airplane mode, including on the first launch after a fresh install.
