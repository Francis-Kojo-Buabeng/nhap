---
title: "Task 6b: Home and first-run screens"
status: todo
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

## Prompt

Build the splash, the skippable 3-slide onboarding, the guest welcome screen, the Home tab (emergency banner, quick actions, nearby hospitals) and the hospital list with search and an NHIS filter. Read hospitals through FacilityRepository, using a fake one until Task 5 is merged. Opening the app must not wait for sign-in or the network. Show the offline notice and 'last updated' labels.

## Done when

A new user can reach a hospital or SOS without an account, and Home still shows hospitals in airplane mode, including on the first launch after a fresh install.
