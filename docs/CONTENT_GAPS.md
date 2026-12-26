# Content to check or supply

The app data is in `assets/data/`. For the prototype, gaps are filled from public sources until the real information arrives. This page says what to check or replace.

## First-aid guides: all 15 need a clinical review

A public source is not a clinical review. **No real patient may use these guides until a clinician has checked them** (see [DEPLOYMENT.md](DEPLOYMENT.md)). Each guide lists its sources in `knowledge_packs.json`. Most are from the UK, so ask the reviewer whether the advice suits Ghana.

- **Text from the designs:** Heavy bleeding, Snake bite or poisoning, Labour has started, Child with fever, High blood pressure, Sprains and strains. The words are unchanged; only sources were added.
- **Text written from public sources, in our own words:** Choking, Severe allergic reaction, Asthma attack, Burns, Diabetes, Arthritis, Mental health, Infectious diseases, Climate conditions.

Ask the reviewer about these first:

- **Labour has started:** no source was found for "Do not pull the baby or press on her belly". "Let her rest on her left side" is only partly supported: St John says to stay lying down with a pillow under the right hip.
- **Heavy bleeding:** sources disagree about soaked cloth. Our text and the NHS say to add more on top. The British Red Cross says to replace it. No source was found for "Lay the person down and keep them warm".
- **Snake bite or poisoning:** the NHS and the Red Cross also say not to give a poisoned person anything to drink. Our text does not say this.
- **Choking:** the steps do not cover what to do in pregnancy or when the person stops responding.
- **Asthma attack:** it gives an inhaler dose (up to 10 puffs), taken from the NHS.

Some steps say "Call 193" in the text itself. If the ambulance number changes, edit the guides as well as `emergency_numbers.json`. The mental health helpline, 0800 678 678, comes from [a September 2025 news report](https://www.myjoyonline.com/world-suicide-prevention-day-mental-health-authority-calls-for-compassionate-narrative/). It has been out of service in the past, so call it to check before release.

## NHIS cover

It follows the [NHIA benefits page](https://www.nhis.gov.gh/benefits), read on 26 December 2026. This differs from the designs: see "Known differences" in [design/README.md](design/README.md).

## Audio

None is recorded yet. Each guide needs an English and a Twi file, 30 in all, named `assets/audio/<guide id>_en.mp3` and `assets/audio/<guide id>_tw.mp3`. Twi needs a fluent speaker, after the clinical review. When a file exists, add it to that guide's `audioAssets`. A test fails if a guide lists a file that is not there.

## Photos

Each facility needs its own photo, which the team has permission to use, in `assets/images/facilities/`:

- `knust_hospital.jpg`
- `ayeduase_chps.jpg`
- `emena_community_hospital.jpg`
- `effia_nkwanta_regional_hospital.jpg`
- `prestea_government_hospital.jpg`
- `himan_chps.jpg`

A search of Wikimedia Commons found no reusable photo of any of the six, but its search was partly unavailable, so it is worth another look. Do not use a photo of a different hospital. Add the folder to `pubspec.yaml` with the first photo. Until then, screens must show a plain fallback.

## Facilities

- **Map positions** for KNUST Hospital, Effia Nkwanta, Ayeduase, Emena and Himan come from OpenStreetMap. The last three are the middle of the town, not a building. Prestea is an estimate. Distances will not match the designs.
- **Invented:** phone numbers, beds, status, opening hours, ratings and the lists of departments. Emena Community Hospital and the two CHPS compounds are not confirmed as real facilities.
- **Phone numbers stay invented on purpose**, so that testing never rings a real emergency desk. They follow the pattern `0300000011`. Nobody has checked that they are unused, so do not call them.
- **Ratings** are lower than in the designs, because they must match the reviews that the seed script writes.
