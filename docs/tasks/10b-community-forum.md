---
title: "Task 10b: Community forum"
status: todo
owner: to be agreed
weeks: required, after the core tasks
---

# Task 10b: Community forum

## Before starting

Agree the forum collections, add them to section 5 of the architecture file, and decide who checks posts before they appear (there is no admin app).

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 2, rule 10; section 5 (add the forum collections here first)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [Forum](../design/Forum.png), `Forum.dc.html`
  - [Question and replies](../design/Question%20and%20replies.png), `ForumThread.dc.html`
  - [Ask a question](../design/Ask%20a%20question.png), `ForumAsk.dc.html`
  - [Report a post sheet](../design/Report%20a%20post%20sheet.png), `ReportPost.dc.html`

Replace `ForumHoldingScreen` in `lib/features/coming_soon/`, and keep its route.

## Prompt

Build the forum screens from docs/design/ through a ForumRepository, with limits on every query, security rules and emulator tests.

## Done when

Guests can read, only signed-in patients can post, and unchecked posts are not visible.
