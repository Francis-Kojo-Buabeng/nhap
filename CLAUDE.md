# NHAP Patient App (Flutter + Firebase Spark)

Offline-first patient mobile app for Ghana: emergency access and facility readiness information.
A standalone student prototype that re-engineers the patient side of the National Health Access Platform (NHAP).
Source of truth for scope: `docs/source/` (read `architecture_and_schema.txt` and `NHAP_Project_Proposal.md` before any large task). Source of truth for how screens look: `docs/design/`.

## Where to go

- Building a task: read `docs/tasks/CONTEXT.md`, then only that task's file in `docs/tasks/`.
- Choosing a task: `docs/BUILD_PLAN.md`. Status: `git grep "^status:" -- "docs/tasks/[0-9]*"`.
- Building or changing any screen: read `docs/design/README.md` first. It links the live design source to use alongside the PNGs.
- Anything else in the docs: `docs/README.md`.

## Non-negotiable constraints

- **Design and testing stage: Firebase Spark (free) plan only.** Do NOT use Cloud Functions, Cloud Storage, or phone/SMS auth. Deployment moves to the paid Blaze plan; what changes then is in `docs/DEPLOYMENT.md`. Do not build those parts now, but keep them easy to add behind the repositories.
- Only test users and demo data until the checklist in `docs/DEPLOYMENT.md` is complete. There is no hospital or doctor side yet, so booking, chat, video and referrals are for test users only.
- With no Cloud Functions, the app cannot send push notifications by itself. For demos, send them from the Firebase console or from an admin script on a team laptop. Never put server keys in the app.
- Patient app only. No clinician or admin app, no web portal.
- **Everything a patient can do in the old NHAP app must be in this one** (team decision), improved where needed. The only exception is "Refer a patient", which the old app blocks for patients.
- Auth: email and password, Google, and anonymous guest sign-in, linked to an account on upgrade (credential linking). Never lose guest data on upgrade. If the email already has an account, linking fails: ask the person to sign in to it, and keep the choices saved on the device. From Google, save only the name and email. Guests create no personal Firestore documents.
- **Referrals are read-only for patients.** There is no "Refer" button and no patient writes to `referrals`. Documents are written by the admin seed script only.
- No diagnosis, symptom checker, prescription, or ML triage. Emergency category buttons only link to first-aid guides and the nearest facility. The "Describe the emergency" box only matches keywords on the phone to suggest a guide; never save, send or log its text.
- Do NOT bulk-download OpenStreetMap tiles. Use small bundled regional tiles with attribution.
- All facility data (beds, status, costs, rosters, referrals) is invented for the prototype. **Do not show "demo", "sample" or "simulated" anywhere in the app** (team decision: the supervisor knows, and no real data has been provided). Keep "last updated" labels. The proposal and `docs/DEPLOYMENT.md` record that the data is invented.
- **Never show an "NHIS co-pay".** The NHIA says there is no co-payment for covered services. Show "NHIS covered", or "Not covered by NHIS, estimated cost" with the amount.
- Collect minimum personal data (name, email; phone and NHIS number optional). Never store diagnoses. Visit reasons, chat messages, voice notes and referral reasons are still health information: protect them, never log them, and ask for consent before the first booking or chat. Users must be able to delete their account and data (Data Protection Act, 2012).

## Stack

Flutter and Dart, go_router, Cloud Firestore (offline persistence on), Firebase Auth, Firebase Cloud Messaging, flutter_map with bundled tiles, geolocator plus a Haversine function, url_launcher, just_audio and a recorder package, Jitsi Meet Flutter SDK, Firebase Local Emulator Suite.

State management: **Riverpod 3**, used everywhere. Its automatic retry is turned off in `main.dart`, to protect the daily quota.

Stay on go_router 17 for now: version 18 uses the separate `material_ui` package, and this app uses the Material library built into Flutter.

Video calls: the public meet.jit.si server needs a signed-in moderator to start a room. Test this early, before building the call screen around it.

## Architecture rules

- Layers: `domain` (models, repository interfaces) -> `data` (Firestore implementations, bundled data) -> `features` (screens, widgets). Features depend on domain interfaces only.
- **No Firestore calls inside widgets.** All reads and writes go through a repository.
- **The emergency path works on a first launch with no internet.** Facilities, first-aid text and emergency numbers ship inside the app in `assets/data/`. Use saved Firestore data when it is newer. Never make startup or SOS wait for sign-in or the network.
- The seed script is an admin tool in `tools/seed/`, not app code. The app's security rules block those writes, so it cannot run from the app.
- Folder layout is in `docs/source/architecture_and_schema.txt` section 6. Keep to it. Referrals live in `features/referrals/`.
- **Reuse components; do not rebuild them.** Before writing a widget, look in `lib/core/widgets/`.
  - Share a piece only when it already appears in two or more places with the same look and the same job. Used by one feature: keep it in that feature's folder. Used by several: `lib/core/widgets/`.
  - Do not share on a guess, for one-off pieces, or when two things only look alike. If a component needs a growing list of options to fit every use, split it.
  - Shared widgets take plain values and callbacks. They never read providers or repositories, or import from `features`, `data` or `domain`.
  - Colours, text styles and button shapes go in `core/theme`, not in a new widget.
- Models are immutable, null-safe, with `fromMap` and `toMap`. Schema field names must match section 5 of the architecture file exactly. If the schema must change, update the doc in the same change.
- One shared plain-English department list. Never display raw abbreviations alone (for example "ENT: Ear, Nose and Throat Care").
- Emergency numbers (112, 191, 192, 193) are editable data, not hardcoded in widgets: bundled defaults, replaced by `app_config/emergency_numbers` when it is available.
- Shift codes: WD, MS, AS, NS, OF, HO, LV, NA. Booking must block or warn on dates with no physician on duty. A month with no roster means "not published yet", not "no doctor".
- **A booking is a request, not a confirmed slot.** The app cannot see other patients' bookings, and Firestore transactions fail offline. New bookings are always `PENDING`. A booking made offline shows "Waiting to send" until the server accepts it.
- Language choice applies ONLY to first-aid audio. Menus, buttons and written guide steps stay in English.
  - Available: English (`en`), Twi (`tw`). Shown but disabled as "Coming soon": Ga (`ga`), Ewe (`ee`), Dagbani (`dag`), Hausa (`ha`).
  - Define the languages once (code, name, isAvailable), in that order, and have every screen read that list. Adding one later should need only its audio files, asset entries and `isAvailable = true`.
  - Guests: save the choice on the device. Signed-in users: also save it to `users.preferredLanguage`. Keep a guest's choice on sign-up.
  - Unknown or unavailable saved value: use English. Missing Twi file: show a short notice with "Play in English".
  - Every guide uses the same audio panel. With no recordings, it shows "Audio coming soon. Follow the steps below." and no buttons.
  - Audio is bundled and must play offline. Never generate or invent audio; list any missing files.
- The community forum is required, because the old app has it, but it has no schema yet. Add its collections to section 5 of the architecture file before coding it, and build it after the core features.

## UI rules (from the audit)

- Four tabs: Home, SOS, My Care, Profile. One hospital page with four tabs: Services and Hours, Doctors and Shifts, Book Visit, About and Reviews.
- My Care has three segments: Appointments, Doctor Chats, Referrals (read-only).
- Respect `SafeArea` on every screen. Minimum 48dp touch targets. Vector icons only, no emojis.
- Match the approved screen designs in `docs/design/`. Where they differ from the colours or layout in `docs/source/`, the designs win; update the docs in the same change.
- Colours: NHAP Emerald #0B8468, open/on duty #15803D, SOS/closed #B91C1C, pending/cost notice #92400E, scheduled #1D4ED8, secondary and off duty #475569, ink #0F172A, page #F1F5F4, cards #FFFFFF, soft tint #E2F2EC. Define them once in `core/theme`.
- Shape: cards 18 radius with no border, pill buttons 26, inputs 16.
- Fonts: Archivo (headings) and Source Sans 3 (body), bundled in the app so they work offline.
- Every edit form has Save and Cancel. No dead buttons or icons.
- Every cached record shows a "last updated" label.

## Quota discipline (Spark limits: 50k reads and 20k writes per day)

- No unbounded listeners. Use `limit()`, pagination and one-time reads for static data (facilities, knowledge packs).
- Prefer cache-first reads for static collections.
- A query that filters or sorts on more than one field usually needs an entry in `firestore.indexes.json`. Firestore indexes single fields by itself, so do not add entries for those.
- SOS, facility list and guides must keep working when the daily quota is used up.

## Security rules

- Patients can reach only their own `users`, `appointments` and `consultation_threads` documents (including `messages`). They may edit their own `users` profile; the other collections are limited as below.
- `appointments`: created with `status == "PENDING"`. After that the only change allowed is `PENDING` or `CONFIRMED` to `CANCELLED`.
- `consultation_threads`: the ID is `{patientUid}_{clinicianId}`, created with `isBlockedByClinician == false`. After that a patient may change only `lastMessagePreview` and `lastMessageAt`, and only while not blocked.
- `messages`: patients cannot edit them.
- A patient's messages must have `senderType == "PATIENT"`, and none may be sent in a blocked thread.
- `facilities` (with `service_schedules`), `clinicians` (with `shifts`), `knowledge_packs`, `app_config`: read-only for clients.
- Exception: `facilities/{facilityId}/reviews`: signed-in (not guest) patients may write a review under their own `patientUid`, rating 1 to 5. The review ID is the patient's uid, so each patient has one review per facility. Clients cannot update `averageRating` or `reviewCount`; compute them from the reviews on the device.
- `referrals`: read only where `resource.data.patientUid == request.auth.uid`; no client writes.
- Account deletion: the patient may delete their own profile, appointments, threads, messages and reviews. Delete `messages` before their thread, because Firestore does not remove them with it. Referrals stay read-only; the admin script removes them.
- Every rule change needs a matching emulator test (allowed case, denied case, invalid-value case).

## Testing and "done"

A task is done only when:
1. `flutter analyze` is clean and `flutter test` passes.
2. Emulator rules tests pass (`firebase emulators:exec`) when rules or data access changed.
3. The feature works in **airplane mode** where it is meant to (SOS path, facility list, referrals, guides).
4. New logic has unit tests (Haversine, roster guard, NHIS cost label, referral prefill).
5. Docs in `docs/source/` still match the code.

## Commands

- Analyze: `flutter analyze`
- Tests: `flutter test`
- Emulators: `npm --prefix firebase/emulator_tests run emulators`
- Rules and seed tests: `npm --prefix firebase/emulator_tests test` (first time: `npm --prefix firebase/emulator_tests ci` and `npm --prefix tools/seed ci`)
- Seed (emulator): start the emulators, then `npm --prefix tools/seed run seed`. More, including how to remove a test user: `tools/seed/README.md`.

## Working style for the assistant

- Build on existing code and docs. Read before writing. Do not restructure or rename things that already work.
- **Load the skills first.** Before starting any task or slice, check the list of available skills and load every one that fits the work, before writing any code. Say which ones were loaded. If a skill disagrees with this file, this file wins.
- Work in small slices: one task per change. State the plan in a few lines, then implement.
- Never invent package APIs, Firebase limits or citations. If unsure, say so and check pub.dev or the official docs.
- Do not add dependencies without saying why.
- Explain non-obvious code briefly so a team member can defend it in the viva.
- **Never commit without approval.** Leave every change uncommitted, docs and small fixes included. Say what changed in each file, then wait for the user to review it and approve the commit. Approval covers only the changes shown: if they change afterwards, ask again. Check the current branch right before committing.
- Git: commit locally only. Never push; the user pushes to GitHub. After every commit, give the exact push command for the current branch, for example `git push -u origin <branch>`.
