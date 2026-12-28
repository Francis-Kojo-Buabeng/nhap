---
title: "Task 6: SOS tab with bundled map"
status: in-progress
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
  - [Burns](../design/Guide%20Burns.png), `GuideBurns.dc.html`
  - [Choking](../design/Guide%20Choking.png), `GuideChoking.dc.html`
  - [Asthma attack](../design/Guide%20Asthma%20attack.png), `GuideAsthma.dc.html`
  - [Severe allergic reaction](../design/Guide%20Severe%20allergic%20reaction.png), `GuideAllergy.dc.html`
  - [Diabetes](../design/Guide%20Diabetes.png), `GuideDiabetes.dc.html`
  - [Arthritis](../design/Guide%20Arthritis.png), `GuideArthritis.dc.html`
  - [Mental health](../design/Guide%20Mental%20health.png), `GuideMental.dc.html`
  - [Infectious diseases](../design/Guide%20Infectious%20diseases.png), `GuideInfectious.dc.html`
  - [Climate conditions](../design/Guide%20Climate%20conditions.png), `GuideClimate.dc.html`

Read "Known differences" in [the design guide](../design/README.md) first: the images cut off long screens, and the nine newest guides hold placeholder text only.

## Behaviour from the design source

- When the phone's location is off or slow, show "Location unavailable". The four call buttons stay at the top.
- The language picker is a bottom sheet over a dimmed page. It is titled "Audio language", says "For first-aid audio only. The app stays in English.", and has a Close button.
- English and Twi can be selected, and the current one shows "Selected". The other four are disabled and show "Coming soon".
- Opening the picker pauses audio that is playing.
- Choosing a language closes the sheet and gets that audio ready. It does not start playing.
- "Play in English" switches to English and starts playing straight away.
- The main button reads "Listen in English", "Pause" or "Resume in English", with the chosen language's name.

- The "Describe the emergency" box matches typed words against each guide's `keywords` and offers "Open guide: ...". With no match it says "No matching guide. Call 193 if it is serious." It works offline, and the text is never saved, sent or logged.
- Build the "Speak" button only if speech recognition works offline on the test phones. Otherwise leave it out: no dead buttons.

## Prompt

Build the SOS tab: dial pills for 112, 193, 191 and 192 loaded from editable data (bundled defaults, replaced by app_config/emergency_numbers when available), a nearest-facility bottom sheet with Call and Navigate (Google Maps URL), and a flutter_map view using bundled regional tiles with OpenStreetMap attribution. Do not fetch tiles from the network. Never wait for sign-in or the network. Add emergency category chips and the "Describe the emergency" box, which open matching first-aid guides, with text and bundled audio playback. Build one library screen with two headings, Emergency steps and Health information, sorted by sortOrder, and one guide screen whose red warning box, with a call button, sits above the steps for EMERGENCY guides and below them for INFORMATION guides. Show sources and 'last updated' on every guide. Take the ambulance number from the editable data. Follow the language rules in CLAUDE.md: one shared language list, English and Twi available, the other four disabled as 'Coming soon', and 'Play in English' when a Twi file is missing. Add widget tests for selection, disabled languages, English fallback, keyword matching and the warning box position.

## Done when

The whole SOS flow, including English and Twi audio, works in airplane mode on a mid-range Android phone, including on the first launch after a fresh install (this is the week 8 milestone). Record a short screen capture as evidence.
