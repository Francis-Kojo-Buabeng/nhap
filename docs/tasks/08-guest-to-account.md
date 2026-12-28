---
title: "Task 8: Guest to account"
status: todo
owner: D3
weeks: 8 to 9
---

# Task 8: Guest to account

## Before starting

- Turn on the Google provider in the Firebase console, and add the SHA-1 fingerprint of every laptop's debug key and of the release key. Google sign-in fails on Android builds signed with a key that is not listed.
- Read the current docs for `google_sign_in` on pub.dev and for account linking on firebase.google.com. Do not write the calls from memory.
- Guest sign-in is already done (Task 7): `guestSignInProvider` in `lib/core/session_providers.dart`. Facilities, services and doctors load again by themselves after sign-in. Fill in the methods of `FirebaseAuthRepository` that throw `UnimplementedError`.
- Replace `SignInHoldingScreen` in `lib/features/coming_soon/`, and keep its route. Home always says "Browsing as guest": change it for signed-in people.
- "Send request" in `ConfirmBookingScreen` already sends for people with an account, and opens the sign-in route on top of itself for guests. After sign-in, go back to it instead of Home, so the typed reason is kept. Tapping "Send request" again then asks for consent.
- Consent is saved on the phone for each uid (`SettingsRepository`). Decide whether deleting the account should clear it.
- Add the review form to `ReviewsScreen` ([About and reviews](../design/About%20and%20reviews.png)). It needs the person's first name, so today the screen has a "Sign in to write a review" button instead. `saveReview` is already in `FacilityRepository`.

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
  - [Delete account, Google](../design/Delete%20account,%20Google.png), `DeleteAccountGoogle.dc.html`
  - [Sign in, wrong password](../design/Sign%20in,%20wrong%20password.png), `SignInError.dc.html`
  - [Create account, booking](../design/Create%20account,%20booking.png), `SignUpGate.dc.html`
  - [Create account, chat](../design/Create%20account,%20chat.png), `SignUpGateChat.dc.html`

## Behaviour from the design source

- Build "Sign in to book" as one shared screen that returns to the booking that opened it. Task 10 uses the same screen for referral bookings; only the back and next screens differ.
- Build "Create account" once too. Opened from a booking or chat, it continues to health consent and then back to that booking or chat, not to Home.
- Password boxes have a button to show or hide the password.
- "Continue with Google" is on Sign in, Create account, Sign in to book and Sign in to message. It needs internet: offline, say so.
- A Google account that is already registered cannot be linked to the guest, so sign in to it and keep the choices saved on the device.
- Test one email used both ways: password first then Google, and Google first then password. The person must never end up with two accounts or lose their data.
- Someone with only Google has no password, so Delete account has one button, "Confirm with Google and delete", instead of the password box and "Delete my account".

## Prompt

Implement AuthRepository, ProfileRepository and AccountDeletionRepository. AuthRepository has anonymous sign-in on first launch and email/password registration that links the anonymous credential to the new account so the uid and data are preserved. Sign in anonymously in the background: the app must open and work if it fails. If the email already has an account, linking fails, so offer sign-in to that account and keep the language choice. Add Google sign-in with the google_sign_in package, linking the guest in the same way and saving only the name and email. Refresh the ID token after linking so the rules stop treating the person as a guest. Prompt for sign-up only when booking, messaging a doctor or saving a profile. Add sign-in, password reset, a profile screen with Save and Cancel, the first-aid audio language setting (keep a guest's choice on sign-up) with English and Twi pack status, and delete-account that asks for the password or Google confirmation, then removes messages, threads, appointments, reviews, the profile and the sign-in account, in that order. It needs internet, and must be safe to run again if it stops halfway. Tell the user that referral records are removed separately by the team. Write emulator tests that the uid is unchanged after linking, that an existing email is handled, and that no patient data except referrals is left after deletion.

## Done when

A guest who upgrades keeps their data, verified by a test.
