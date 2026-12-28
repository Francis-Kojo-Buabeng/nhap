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

Only Heavy bleeding has audio, for testing. Its two clips still need the clinical review, a check by a fluent Twi speaker, and permission from the voice provider (or a new recording). The other 14 guides have none. Each guide needs an English and a Twi file, 30 in all, named `assets/audio/<guide id>_en.mp3` and `assets/audio/<guide id>_tw.mp3` (M4A and WAV also work, but WAV files are large). Twi needs a fluent speaker, after the clinical review. List each file in its guide's `audioAssets`. Until a guide has an English file, it shows "Audio coming soon. Follow the steps below." and no buttons. Tests fail if a guide lists a file that is not there, or has Twi without English.

## Photos

All six facilities have a photo in `assets/images/facilities/`, supplied by the team. **The source of each photo, and permission to use it, are not recorded yet.** Fill these in before any public release:

- `knust_hospital.jpg`: source to be recorded.
- `emena_community_hospital.jpg`: source to be recorded.
- `himan_chps.jpg`: source to be recorded.
- `prestea_government_hospital.jpg`: source to be recorded. It is small (535 x 383 pixels), so a larger one would look better.
- `effia_nkwanta_regional_hospital.jpg`: has a citinewsroom.com watermark. Replace it, or get permission from Citi Newsroom.
- `ayeduase_chps.jpg`: a drawing of a large hospital, used as a stand-in. Replace it with a real photo.

To replace one, keep the file name. Use a real JPG (not a renamed PNG), landscape, about 1200 x 800 pixels and under 300 KB. A test checks the format and size.

## Facilities

- **Map positions** for KNUST Hospital, Effia Nkwanta, Ayeduase, Emena and Himan come from OpenStreetMap. The last three are the middle of the town, not a building. Prestea is an estimate. Distances will not match the designs.
- **Invented:** phone numbers, beds, status, opening hours, ratings and the lists of departments. Emena Community Hospital and the two CHPS compounds are not confirmed as real facilities.
- **Phone numbers stay invented on purpose**, so that testing never rings a real emergency desk. They follow the pattern `0300000011`. Nobody has checked that they are unused, so do not call them.
- **Also invented, in `tools/seed/data/`:** clinicians, shifts, clinic hours, costs, reviews and referrals. Dr. Faustina Eshun, Dr. Mark, Dr. Dzomeku and Dr. Owusu come from the designs. **Dr. Faustina Eshun is also named in the old NHAP app, so may be a real person:** get permission or change the name before any public release. The other names are made up. **Holidays:** the 2027 Eid dates are estimates, and holidays that the government moves to another day must be added by hand (see `tools/seed/README.md`).
- **Emena Community Hospital is not NHIS accredited**, so all its services show as not covered.
- **Ratings** are lower than in the designs, because they must match the reviews that the seed script writes.
