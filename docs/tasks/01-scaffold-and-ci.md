---
title: "Task 1: Scaffold and CI"
status: done
owner: all
weeks: 3
---

# Task 1: Scaffold and CI

Note: `flutter analyze --fatal-infos` and `flutter test` were clean on 2026-12-24, and the GitHub Actions run for commit aa278a4 passed.

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 4B (four tabs); section 6 (folder layout)

## Prompt

Create the Flutter project skeleton following the lib/ layout in docs/source/architecture_and_schema.txt section 6. Add go_router with an empty four-tab shell (Home, SOS, My Care, Profile) inside SafeArea, the theme from CLAUDE.md (colours, fonts, corner shapes) in core/theme, set up Riverpod (once the team confirms it), and a GitHub Actions workflow that runs flutter analyze and flutter test. No features yet.

## Done when

App launches with four labelled tabs, CI is green on a pull request.
