# Content the team still has to supply

The app data is in `assets/data/`. This page lists what is missing from it. Nobody may invent medical advice or audio to fill a gap.

## Guides with no text yet

The designs hold only placeholder text for these nine old-app topics, so they are **not in the app data**. An empty emergency guide is worse than none. To add one, put its reviewed text in `knowledge_packs.json` with the sort number below.

Emergency steps:

- 2: Choking
- 3: Severe allergic reaction
- 4: Asthma attack
- 5: Burns

Health information:

- 3: Diabetes
- 4: Arthritis
- 5: Mental health
- 6: Infectious diseases
- 7: Climate conditions

The SOS screen has a "Choking" chip. Hide any chip whose guide is missing, because dead buttons are not allowed.

## Guides with text, still to be checked

The text comes from the designs, which mark it as a draft. All six need **a clinical review and at least one real source**: Heavy bleeding, Snake bite or poisoning, Labour has started, Child with fever, High blood pressure, Sprains and strains.

Some steps say "Call 193" in the text itself. If the ambulance number changes, edit the guides as well as `emergency_numbers.json`.

## Audio

No audio is recorded yet. Each of the six guides needs an English and a Twi file, 12 in all, named `assets/audio/<guide id>_en.mp3` and `assets/audio/<guide id>_tw.mp3`. When a file exists, add it to that guide's `audioAssets`. A test fails if a guide lists a file that is not there.

## Photos

Each facility needs its own photo, which the team has permission to use, in `assets/images/facilities/`:

- `knust_hospital.jpg`
- `ayeduase_chps.jpg`
- `emena_community_hospital.jpg`
- `effia_nkwanta_regional_hospital.jpg`
- `prestea_government_hospital.jpg`
- `himan_chps.jpg`

Add that folder to `pubspec.yaml` with the first photo. Until then, screens must show a plain fallback.

## Facts to know about the facility data

- It is all invented for the prototype, including phone numbers, beds and status. Coordinates are approximate.
- The phone numbers follow the pattern `0300000011`. Nobody has checked that they are unused, so do not call them in tests.
- Ratings and review counts are lower than in the designs, because they must match the reviews that the seed script writes.
- The designs show general outpatient care as "Not covered by NHIS". Confirm this with the supervisor before part 4b is reviewed.
