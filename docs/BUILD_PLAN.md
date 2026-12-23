AI-assisted build plan

How to use: start each task in a fresh assistant session at the repo root (so it reads CLAUDE.md). Paste the prompt, review the diff, run the checks, then commit. One task per branch. A second person reviews before merge.

For any task with a screen, add to the prompt: "Match the screens in docs/design/."

Owner letters follow the team split: D1 = Firebase, seed, SOS and offline; D2 = design system, shell, hospital page; D3 = auth, booking, My Care, chat, profile, referrals UI.

Target weeks come from the proposal schedule.

Task 1: Scaffold and CI (all, week 3)

Prompt: "Create the Flutter project skeleton following the lib/ layout in docs/source/architecture_and_schema.txt section 6. Add go_router with an empty four-tab shell (Home, SOS, My Care, Profile) inside SafeArea, the theme from CLAUDE.md (colours, fonts, corner shapes) in core/theme, set up Riverpod (once the team confirms it), and a GitHub Actions workflow that runs flutter analyze and flutter test. No features yet."

Done when: app launches with four labelled tabs, CI is green on a pull request.

Task 2: Domain contracts (D1 + D3 together, week 3 to 4)

Prompt: "From section 5 of the architecture file, generate immutable Dart models with fromMap/toMap for Facility, ServiceSchedule, Clinician, MonthShiftRoster, Appointment, ConsultationThread, ChatMessage, KnowledgePack and Referral. Then write abstract repository interfaces: FacilityRepository, RosterRepository, BookingRepository, ConsultationRepository, EmergencyRepository, AuthRepository, ReferralRepository. Field names must match the schema exactly. Add round-trip unit tests for every model."

Done when: all three developers have read and approved the interfaces. After this, work can run in parallel.

Task 3: Firebase, rules v1 and emulator tests (D1, week 4)

Prompt: "Set up the Firebase Local Emulator Suite for Firestore and Auth. Write firestore.rules following the Security rules section of CLAUDE.md, including referrals (read only when patientUid matches, no writes). Patients may post only PATIENT messages, none in a blocked thread, and signed-in (not guest) patients may write a facility review under their own patientUid with rating 1 to 5. Write emulator tests: own data allowed, other user's data denied, writes to facilities/clinicians/knowledge_packs/referrals denied, invalid appointment status denied, guest review denied, rating outside 1 to 5 denied, message in a blocked thread denied. Add firestore.indexes.json entries for every query we plan (including referrals by patientUid and createdAt descending)."

Done when: all rules tests pass in the emulator, including the denied cases.

Task 4: Seed script (D1, week 4)

Prompt: "Write lib/data/seed/firestore_seeder.dart that loads the Ghana demo dataset: at least 6 facilities (Prestea Government Hospital, KNUST Hospital, Effia Nkwanta Regional Hospital and some CHPS compounds) with distinct photoUrl, plain-English departments, service schedules with real hours, clinicians, one month of shifts using the 8 codes (include days with zero physicians), knowledge packs (audioAssets for en and tw only; never invent audio, list missing files), some demo reviews, and 5 to 8 demo referrals for a test patient. Mark everything as demo data. Spell-check all text. It must run against the emulator."

Done when: seeding the emulator gives a complete dataset, and a rules test confirms the test patient can read only their own referrals.

Task 5: Offline layer and nearest facility (D1, week 5 to 6)

Prompt: "Enable Firestore offline persistence. Implement FacilityRepository so facility reads are cache-first. Implement a Haversine calculator in core/utils and a use case that ranks cached facilities by distance from a given coordinate. Add unit tests with known distances, and a test that ranking works with no network (fake repository). Show a 'last updated' label from facility.updatedAt."

Done when: unit tests pass, and on a real phone in airplane mode the nearest-facility list still appears.

Task 6: SOS tab with bundled map (D1, week 6 to 8)

Prompt: "Build the SOS tab: dial pills for 112, 193, 191 and 192 loaded from editable data, a nearest-facility bottom sheet with Call and Navigate (Google Maps URL), and a flutter_map view using bundled regional tiles with OpenStreetMap attribution. Do not fetch tiles from the network. Add emergency category chips that open matching first-aid guides, with text and bundled audio playback. Follow the language rules in CLAUDE.md: one shared language list, English and Twi available, the other four disabled as 'Coming soon', and 'Play in English' when a Twi file is missing. Add widget tests for selection, disabled languages and English fallback."

Done when: the whole SOS flow, including English and Twi audio, works in airplane mode on a mid-range Android phone (this is the week 8 milestone). Record a short screen capture as evidence.

Task 6b: Home and first-run screens (D2, week 5 to 7)

Prompt: "Build the splash, the skippable 3-slide onboarding, the guest welcome screen, the Home tab (emergency banner, quick actions, nearby hospitals) and the hospital list with search and an NHIS filter. Read hospitals through FacilityRepository, using a fake one until Task 5 is merged. Show the offline notice and 'last updated' labels."

Done when: a new user can reach a hospital or SOS without an account, and Home still shows saved hospitals in airplane mode.

Task 7: Hospital page, shifts and booking guard (D2 then D3, week 6 to 10)

Prompt: "Build the unified hospital page with four tabs per the architecture file. Services and Hours grouped by day with real times and status. Doctors and Shifts showing 'On duty today' first, plus the monthly calendar with the red zero-physician warning and the department rosters. About and Reviews with the full description and written reviews; work out the average rating from the reviews on the device. Build the three-step booking flow: department or doctor, date and slot (dates with zero physicians blocked), confirm with estimated co-pay. Put the roster-check logic in a pure Dart class with unit tests for every day type in the seed data."

Done when: a test tries every zero-physician day in the seed and none can be booked.

Task 8: Guest to account (D3, week 8 to 9)

Prompt: "Implement AuthRepository with anonymous sign-in on first launch and email/password registration that links the anonymous credential to the new account so the uid and data are preserved. Prompt for sign-up only when booking, messaging a doctor or saving a profile. Add sign-in, password reset, a profile screen with Save and Cancel, the first-aid audio language setting (keep a guest's choice on sign-up) with English and Twi pack status, and delete-account that removes the user's data. Write emulator tests that the uid is unchanged after linking."

Done when: a guest who upgrades keeps their data, verified by a test.

Task 9: Message Doctor (D3, week 9 to 11)

Before starting: test that a Jitsi call can actually be started. The public meet.jit.si server needs a signed-in moderator.

Prompt: "Build My Care > Doctor Chats using ConsultationRepository: thread list, chat with text, short voice notes (record, compress, store as base64 in the message document, with a hard size cap well under the 1 MiB Firestore limit), a Jitsi video call button using jitsiRoomName, and a read-only state when isBlockedByClinician is true. Never show a clinician's phone number. Provide a small script that posts simulated doctor replies for tests."

Done when: a message sent offline appears and syncs after reconnecting, with no duplicates.

Task 9b: My Care appointments (D3, week 9 to 10)

Prompt: "Build the Appointments segment of My Care: upcoming and past visits with status, co-pay and booking reference, read through BookingRepository with a limit."

Done when: a new booking appears in the list, including when made offline.

Task 10: Referrals, read-only (D3 with D1 rules, week 10 to 11)

Prompt: "Add the Referrals segment to My Care. Build ReferralRepository (query by patientUid, ordered by createdAt descending, with a limit), a card list (destination, department, urgency, status, plain-English reason, last updated), a detail sheet with Call Desk and Navigate, and a Book Visit action that opens the booking flow with facility and department prefilled; roster guard and co-pay preview must still apply. No create or edit UI anywhere. Add widget tests and add referral cases to the emulator tests."

Done when: referrals display offline, a patient cannot read another patient's referral, and no write is possible from the client.

Task 10b: Community forum (owner to be agreed, only if core tasks are done)

Before starting: agree the forum collections, add them to section 5 of the architecture file, and decide who checks posts before they appear (there is no admin app).

Prompt: "Build the forum screens from docs/design/ through a ForumRepository, with limits on every query, security rules and emulator tests."

Done when: guests can read, only signed-in patients can post, and unchecked posts are not visible.

After the build (weeks 11 to 14)
Task 11, quota test: count reads and writes per screen in a normal session; fix any listener or query that is heavy.
Task 12, sync test: script over 100 offline writes, reconnect, verify no loss or duplicates.
Task 13, speed test: time cold start to a usable SOS tab on a mid-range phone; target under 2 seconds.
Task 14, release: signed APK, README, final docs sync.

Tasks 11 to 13 produce the evidence for Table 4 in the proposal. The usability study (about 20 participants) and baseline timings on the current NHAP app are done by people, not by the assistant.

Review prompt (use in a separate session before merging)

"Review this diff against CLAUDE.md and docs/source/architecture_and_schema.txt. List: rule violations, schema mismatches, missing tests, queries without indexes, unbounded listeners, and anything that would fail offline. Do not rewrite the code."