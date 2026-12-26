# From prototype to real patients

The project is in the design and testing stage: Firebase Spark (free) plan, test users, demo data. **Nothing here is needed to finish the build tasks.** Everything here is needed before the public uses the app.

## What could go public first

| Part | Needs before real use |
|---|---|
| Emergency calls, first-aid guides, nearest hospital | Confirmed numbers, clinical review, verified hospital data |
| Hours, doctors on duty, beds, NHIS cover | Someone at each hospital who keeps it current |
| Booking, chat, video, referrals | A hospital and clinician side, with real staff answering |

## Moving from Spark to Blaze

Use a separate Firebase project for production, so test data never mixes with real data. Blaze bills for use above the free amounts, so set budget alerts first. An alert warns you; it does not stop the spending.

| Now, on Spark | On Blaze |
|---|---|
| Bookings are requests and slots cannot be reserved | A Cloud Function checks the roster and reserves the slot |
| The team sends test notifications by hand | A Cloud Function sends them when a booking or message changes |
| The app deletes account data; the admin script removes referrals | A Cloud Function deletes everything |
| Voice notes sit inside message documents | Cloud Storage, with its own rules |
| Ratings are worked out on the phone | A Cloud Function keeps the average |
| Public Jitsi server | A hosted or self-run video service with access control |

The app reaches data through repositories, so most of this changes the `data` layer and not the screens.

## Checklist before a public release

- [ ] The current emergency numbers are confirmed with the authorities. Sources disagree about 191, 192 and 193.
- [ ] A clinician has reviewed every first-aid guide, in English and in the Twi audio.
- [ ] All invented data is gone. The app does not mark it on screen, so check every collection and `assets/data/`. Real facility data is verified and has an owner.
- [ ] NHIS wording and cover are checked with the NHIA.
- [ ] A data protection review is done under Act 843, including registration, consent, how long data is kept, and where Firebase stores it.
- [ ] A privacy policy is published, with a way to ask for account deletion outside the app.
- [ ] There is written permission to use the NHAP name and the hospital photos.
- [ ] A Google Play organisation account exists (required for health apps), and the Health apps declaration is complete.
- [ ] The release build has its own signing key. It uses the debug key today.
- [ ] Firebase App Check, crash reporting, backups and usage alerts are on.
- [ ] Someone independent has reviewed the security rules.
- [ ] A blocked patient cannot delete a chat and start it again unblocked. The rules allow this today, because patients must be able to delete their data. On Blaze, let only a Cloud Function delete chats, or keep the block in a separate record.
- [ ] The app is tested on low-cost phones, on weak networks, and by people outside the university.
- [ ] A named person responds when something breaks.
