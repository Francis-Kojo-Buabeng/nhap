---
title: "Task 10: Referrals, read-only"
status: todo
owner: D3 with D1 rules
weeks: 10 to 11
---

# Task 10: Referrals, read-only

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 3A.5 (referrals); section 4B.3 (My Care); section 5.7 (`referrals`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Referrals](../design/Referrals.png), `Referrals.dc.html`
  - [Referral detail](../design/Referral%20detail.png), `ReferralDetail.dc.html`
  - [Referral pick date](../design/Referral%20pick%20date.png), `BookDateEye.dc.html`
  - [Referral confirm](../design/Referral%20confirm.png), `BookConfirmEye.dc.html`
  - [Sign in, referral](../design/Sign%20in,%20referral.png), `SignInGateEye.dc.html`
  - [Sent, referral](../design/Sent,%20referral.png), `BookSentEye.dc.html`

## Behaviour from the design source

- "Sign in, referral" is the same screen as "Sign in to book" from [Task 8](08-guest-to-account.md). Reuse it; do not build a second one. After sign-in it goes to "Sent, referral", and Back returns to "Referral confirm".

## Prompt

Add the Referrals segment to My Care. Build ReferralRepository (query by patientUid, ordered by createdAt descending, with a limit), a card list (destination, department, urgency, status, plain-English reason, last updated), a detail sheet with Call Desk and Navigate, and a Book Visit action that opens the booking flow with facility and department prefilled; roster guard and cost preview must still apply. No create, edit or delete UI anywhere. Add widget tests and add referral cases to the emulator tests.

## Done when

Referrals display offline, a patient cannot read another patient's referral, and no write is possible from the client.
