---
title: "Task 6: SOS tab with bundled map"
status: todo
owner: D1
weeks: 6 to 8
---

# Task 6: SOS tab with bundled map

## Inputs

- [Architecture and schema](../source/architecture_and_schema.txt): section 3A.1 (SOS hub); section 4B.2 (SOS tab); section 5.2 (`facilities`); section 5.6 (`knowledge_packs`)
- Screens to match, as image and source file ([how to read the source](../design/README.md)):
  - [SOS](../design/SOS.png), `SOS.dc.html`
  - [Location unavailable](../design/Location%20unavailable.png), `LocationUnavailable.dc.html`
  - [Library](../design/Library.png), `FirstAid.dc.html`
  - [First-aid guide](../design/First-aid%20guide.png), `Guide.dc.html`
  - [Playing](../design/Playing.png), `AudioPlaying.dc.html`
  - [Paused, Twi](../design/Paused,%20Twi.png), `AudioPaused.dc.html`
  - [Picker open](../design/Picker%20open.png), `AudioPicker.dc.html`
  - [Twi audio missing](../design/Twi%20audio%20missing.png), `AudioTwiMissing.dc.html`
  - [Offline](../design/Offline.png), `AudioOffline.dc.html`
  - [Heavy bleeding](../design/Heavy%20bleeding.png), `GuideBleeding.dc.html`
  - [Labour](../design/Labour.png), `GuideLabour.dc.html`
  - [Child fever](../design/Child%20fever.png), `GuideFever.dc.html`
  - [Bite or poisoning](../design/Bite%20or%20poisoning.png), `GuideBite.dc.html`
  - [High blood pressure](../design/High%20blood%20pressure.png), `GuideBP.dc.html`

## Behaviour from the design source

- When the phone's location is off or slow, show "Location unavailable". The four call buttons stay at the top.
- The language picker is a bottom sheet over a dimmed page. It is titled "Audio language", says "For first-aid audio only. The app stays in English.", and has a Close button.
- English and Twi can be selected, and the current one shows "Selected". The other four are disabled and show "Coming soon".
- Opening the picker pauses audio that is playing.
- Choosing a language closes the sheet and gets that audio ready. It does not start playing.
- "Play in English" switches to English and starts playing straight away.
- The main button reads "Listen in English", "Pause" or "Resume in English", with the chosen language's name.

## Prompt

Build the SOS tab: dial pills for 112, 193, 191 and 192 loaded from editable data (bundled defaults, replaced by app_config/emergency_numbers when available), a nearest-facility bottom sheet with Call and Navigate (Google Maps URL), and a flutter_map view using bundled regional tiles with OpenStreetMap attribution. Do not fetch tiles from the network. Never wait for sign-in or the network. Add emergency category chips that open matching first-aid guides, with text and bundled audio playback. Follow the language rules in CLAUDE.md: one shared language list, English and Twi available, the other four disabled as 'Coming soon', and 'Play in English' when a Twi file is missing. Add widget tests for selection, disabled languages and English fallback.

## Done when

The whole SOS flow, including English and Twi audio, works in airplane mode on a mid-range Android phone, including on the first launch after a fresh install (this is the week 8 milestone). Record a short screen capture as evidence.
