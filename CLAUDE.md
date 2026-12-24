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

- Firebase **Spark (free) plan only**. Do NOT use Cloud Functions, Cloud Storage, or phone/SMS auth.
- With no Cloud Functions, the app cannot send push notifications by itself. For demos, send them from the Firebase console or from an admin script on a team laptop. Never put server keys in the app.
- Patient app only. No clinician or admin app, no web portal.
- Auth: email and password plus anonymous guest sign-in, linked to an account on upgrade (credential linking). Never lose guest data on upgrade.
- **Referrals are read-only for patients.** There is no "Refer" button and no patient writes to `referrals`. Documents are written by the seed script only.
- No diagnosis, symptom checker, prescription, or ML triage. Emergency category buttons only link to first-aid guides and the nearest facility.
- Do NOT bulk-download OpenStreetMap tiles. Use small bundled regional tiles with attribution.
- All facility data (beds, status, co-pays, rosters, referrals) is invented demo data and must be labelled as demo data in the UI.
- Collect minimum personal data (name, email; phone and NHIS number optional). Never store diagnoses. Users must be able to delete their account and data (Data Protection Act, 2012).

## Stack

Flutter and Dart, go_router, Cloud Firestore (offline persistence on), Firebase Auth, Firebase Cloud Messaging, flutter_map with bundled tiles, geolocator plus a Haversine function, url_launcher, just_audio and a recorder package, Jitsi Meet Flutter SDK, Firebase Local Emulator Suite.

State management: **Riverpod** (proposed; the team should confirm, then use it everywhere).

Video calls: the public meet.jit.si server needs a signed-in moderator to start a room. Test this early, before building the call screen around it.

## Architecture rules

- Layers: `domain` (models, repository interfaces) -> `data` (Firestore implementations, seeder) -> `features` (screens, widgets). Features depend on domain interfaces only.
- **No Firestore calls inside widgets.** All reads and writes go through a repository.
- Folder layout is in `docs/source/architecture_and_schema.txt` section 6. Keep to it. Referrals live in `features/referrals/`.
- Models are immutable, null-safe, with `fromMap` and `toMap`. Schema field names must match section 5 of the architecture file exactly. If the schema must change, update the doc in the same change.
- One shared plain-English department list. Never display raw abbreviations alone (for example "ENT: Ear, Nose and Throat Care").
- Emergency numbers (112, 191, 192, 193) are editable data, not hardcoded in widgets.
- Shift codes: WD, MS, AS, NS, OF, HO, LV, NA. Booking must block or warn on dates with no physician on duty.
- Language choice applies ONLY to first-aid audio. Menus, buttons and written guide steps stay in English.
  - Available: English (`en`), Twi (`tw`). Shown but disabled as "Coming soon": Ga (`ga`), Ewe (`ee`), Dagbani (`dag`), Hausa (`ha`).
  - Define the languages once (code, name, isAvailable), in that order, and have every screen read that list. Adding one later should need only its audio files, asset entries and `isAvailable = true`.
  - Guests: save the choice on the device. Signed-in users: also save it to `users.preferredLanguage`. Keep a guest's choice on sign-up.
  - Unknown or unavailable saved value: use English. Missing Twi file: show a short notice with "Play in English".
  - Audio is bundled and must play offline. Never generate or invent audio; list any missing files.
- The community forum is in the screen designs but has no schema yet. Add its collections to section 5 of the architecture file before coding it, and build it after the core features.

## UI rules (from the audit)

- Four tabs: Home, SOS, My Care, Profile. One hospital page with four tabs: Services and Hours, Doctors and Shifts, Book Visit, About and Reviews.
- My Care has three segments: Appointments, Doctor Chats, Referrals (read-only).
- Respect `SafeArea` on every screen. Minimum 48dp touch targets. Vector icons only, no emojis.
- Match the approved screen designs in `docs/design/`. Where they differ from the colours or layout in `docs/source/`, the designs win; update the docs in the same change.
- Colours: NHAP Emerald #0B8468, open/on duty #15803D, SOS/closed #B91C1C, pending/co-pay #92400E, scheduled #1D4ED8, secondary and off duty #475569, ink #0F172A, page #F1F5F4, cards #FFFFFF, soft tint #E2F2EC. Define them once in `core/theme`.
- Shape: cards 18 radius with no border, pill buttons 26, inputs 16.
- Fonts: Archivo (headings) and Source Sans 3 (body), bundled in the app so they work offline.
- Every edit form has Save and Cancel. No dead buttons or icons.
- Every cached record shows a "last updated" label.

## Quota discipline (Spark limits: 50k reads and 20k writes per day)

- No unbounded listeners. Use `limit()`, pagination and one-time reads for static data (facilities, knowledge packs).
- Prefer cache-first reads for static collections.
- Do not add a query without a composite index entry in `firestore.indexes.json`.

## Security rules

- Patients read and write only their own `users`, `appointments` and `consultation_threads` documents (including `messages`).
- A patient's messages must have `senderType == "PATIENT"`, and none may be sent in a blocked thread.
- `facilities`, `clinicians` (with `service_schedules` and `shifts`), `knowledge_packs`: read-only for clients.
- Exception: `facilities/{facilityId}/reviews`: signed-in (not guest) patients may write a review under their own `patientUid`, rating 1 to 5. Clients cannot update `averageRating` or `reviewCount`; compute them from the reviews on the device.
- `referrals`: read only where `resource.data.patientUid == request.auth.uid`; no client writes.
- Every rule change needs a matching emulator test (allowed case, denied case, invalid-value case).

## Testing and "done"

A task is done only when:
1. `flutter analyze` is clean and `flutter test` passes.
2. Emulator rules tests pass (`firebase emulators:exec`) when rules or data access changed.
3. The feature works in **airplane mode** where it is meant to (SOS path, facility list, referrals, guides).
4. New logic has unit tests (Haversine, roster guard, co-pay, referral prefill).
5. Docs in `docs/source/` still match the code.

## Commands

- Analyze: `flutter analyze`
- Tests: `flutter test`
- Emulators: `firebase emulators:start --only firestore,auth`
- Rules tests: `firebase emulators:exec --only firestore "<test command>"`
- Seed (emulator): run the seeder against the emulator, never against production by default.

## Working style for the assistant

- Build on existing code and docs. Read before writing. Do not restructure or rename things that already work.
- Work in small slices: one task per change. State the plan in a few lines, then implement.
- Never invent package APIs, Firebase limits or citations. If unsure, say so and check pub.dev or the official docs.
- Do not add dependencies without saying why.
- Explain non-obvious code briefly so a team member can defend it in the viva.
