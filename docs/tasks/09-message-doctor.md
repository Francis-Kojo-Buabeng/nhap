---
title: "Task 9: Message Doctor"
status: todo
owner: D3
weeks: 9 to 11
---

# Task 9: Message Doctor

## Before starting

Test that a Jitsi call can actually be started. The public meet.jit.si server needs a signed-in moderator.

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 3A.3 (tele-consultation); section 4B.3 (My Care); section 5.5 (`consultation_threads`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Doctor chats](../design/Doctor%20chats.png), `ChatList.dc.html`
  - [Message doctor](../design/Message%20doctor.png), `Chat.dc.html`
  - [Closed chat](../design/Closed%20chat.png), `ChatBlocked.dc.html`
  - [Video call](../design/Video%20call.png), `VideoCall.dc.html`

## Prompt

Build My Care > Doctor Chats using ConsultationRepository: thread list, chat with text, short voice notes (record, compress, store as base64 in the message document, with a hard size cap well under the 1 MiB Firestore limit), a Jitsi video call button using jitsiRoomName, and a read-only state when isBlockedByClinician is true. Never show a clinician's phone number. Provide a small script that posts simulated doctor replies for tests.

## Done when

A message sent offline appears and syncs after reconnecting, with no duplicates.
