---
title: "Task 8: Guest to account"
status: todo
owner: D3
weeks: 8 to 9
---

# Task 8: Guest to account

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 2, rules 8 and 9; section 3B.3 (guest upgrade); section 4B.4 (Profile); section 5.1 (`users`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Sign in](../design/Sign%20in.png), `SignIn.dc.html`
  - [Create account](../design/Create%20account.png), `SignUp.dc.html`
  - [Email already used](../design/Email%20already%20used.png), `EmailUsed.dc.html`
  - [Reset password](../design/Reset%20password.png), `ResetPassword.dc.html`
  - [Sign in to book](../design/Sign%20in%20to%20book.png), `SignInGate.dc.html`
  - [Sign in to message](../design/Sign%20in%20to%20message.png), `MessageGate.dc.html`
  - [Profile](../design/Profile.png), `Profile.dc.html`
  - [Edit profile](../design/Edit%20profile.png), `EditProfile.dc.html`
  - [Language](../design/Language.png), `Language.dc.html`
  - [Delete account](../design/Delete%20account.png), `DeleteAccount.dc.html`

## Behaviour from the design source

- Build "Sign in to book" as one shared screen that returns to the booking that opened it. Task 10 uses the same screen for referral bookings; only the back and next screens differ.

## Prompt

Implement AuthRepository with anonymous sign-in on first launch and email/password registration that links the anonymous credential to the new account so the uid and data are preserved. Sign in anonymously in the background: the app must open and work if it fails. If the email already has an account, linking fails, so offer sign-in to that account and keep the language choice. Refresh the ID token after linking so the rules stop treating the person as a guest. Prompt for sign-up only when booking, messaging a doctor or saving a profile. Add sign-in, password reset, a profile screen with Save and Cancel, the first-aid audio language setting (keep a guest's choice on sign-up) with English and Twi pack status, and delete-account that asks for the password, then removes messages, threads, appointments, reviews, the profile and the sign-in account, in that order. It needs internet, and must be safe to run again if it stops halfway. Tell the user that referral records are removed separately by the team. Write emulator tests that the uid is unchanged after linking, that an existing email is handled, and that no patient data except referrals is left after deletion.

## Done when

A guest who upgrades keeps their data, verified by a test.
