---
title: "Task 9: Message Doctor"
status: todo
owner: D3
weeks: 9 to 11
---

# Task 9: Message Doctor

## Before starting

Test that a Jitsi call can actually be started. The public meet.jit.si server needs a signed-in moderator. The Jitsi Flutter SDK needs Android 8 (minSdkVersion 26) or newer, so agree with the team whether to raise the app's minimum before adding it.

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 3A.3 (tele-consultation); section 4B.3 (My Care); section 5.5 (`consultation_threads`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Doctor chats](../design/Doctor%20chats.png), `ChatList.dc.html`
  - [Message doctor](../design/Message%20doctor.png), `Chat.dc.html`
  - [Closed chat](../design/Closed%20chat.png), `ChatBlocked.dc.html`
  - [Video call](../design/Video%20call.png), `VideoCall.dc.html`
  - [Health information consent](../design/Health%20information%20consent.png), `HealthConsent.dc.html` (shared with Task 7)
  - [New chat](../design/New%20chat.png), `NewChat.dc.html`
  - [Chat, Dr. Dzomeku](../design/Chat,%20Dr.%20Dzomeku.png), `ChatDzomeku.dc.html` (a chat with no messages yet)

The consent screen is built (Task 7): call `hasOrAsksHealthConsent` in `lib/features/consent/` before the first message.

Replace `DoctorChatHoldingScreen` in `lib/features/coming_soon/`, and keep its route.

## Prompt

Build My Care > Doctor Chats using ConsultationRepository: thread list with a "New chat" button that opens the list of doctors who accept messages, chat with text, short voice notes (record, compress, store as base64 in the message document inside the repository so screens only handle audio bytes, with a hard size cap well under the 1 MiB Firestore limit), a Jitsi video call button using jitsiRoomName, and a read-only state when isBlockedByClinician is true. Never show a clinician's phone number. Tell people to call 112 or 193 in an emergency, and ask for consent before the first message. Create threads with the ID {patientUid}_{clinicianId}. Provide a small script that posts simulated doctor replies for tests.

## Done when

A message sent offline appears and syncs after reconnecting, with no duplicates.
