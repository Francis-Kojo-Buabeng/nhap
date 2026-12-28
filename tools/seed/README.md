# Seed script

Fills Firestore with the prototype's data. Run it on a team laptop. It is never part of the app: the app's security rules block these writes.

**Run it again before every demo and before the usability study.** The rosters cover only this month and the next two. After that, booking shows "roster not published yet".

## Use it with the emulator

```
npm --prefix tools/seed ci                          # first time only
npm --prefix firebase/emulator_tests run emulators  # leave this running
npm --prefix tools/seed run seed                    # in a second terminal
```

It also creates a test patient, who owns the referrals: `patient@example.com`, password `patient-123`. This account exists only in the emulator.

Running it again is safe. Every document has a fixed ID, so nothing is duplicated. It resets the seeded documents, but keeps the test patient's profile, visits and chats.

## After changing the clinicians

The Dart booking tests read a copy of the seed rosters. Update it after changing `data/clinicians.json`, `data/holidays.json` or the roster code, or a seed test fails:

```
npm --prefix tools/seed run roster-fixture
```

## Remove a test user

Deletes the account, profile, visits, chats with their messages, reviews and referrals:

```
npm --prefix tools/seed run remove-user -- --uid <uid>
```

Use it after someone deletes their account in the app too, because the app cannot delete referrals.

## Use it with a real project

Both commands refuse a real project unless you add two options. Use only the team's test project, never one with real patients.

1. Get a service account key from the Firebase console and save it **outside this repo**. Never commit it.
2. Set `GOOGLE_APPLICATION_CREDENTIALS` to the full path of that file.
3. Sign up a test account in the app, and copy its uid from the Firebase console.
4. Run:

```
npm --prefix tools/seed run seed -- --project <project id> --allow-real-project --patient-uid <uid>
npm --prefix tools/seed run remove-user -- --project <project id> --allow-real-project --uid <uid>
```

One seed run makes about 460 writes, out of 20,000 a day on the free plan.

## Change the data

Facilities, guides and emergency numbers come from `assets/data/`, which the app also bundles. The rest is in `data/`:

| File | What to know |
|---|---|
| `services.json` | `days`: 1 = Monday to 7 = Sunday. `nhisCovered` follows the [NHIA benefits page](https://www.nhis.gov.gh/benefits). |
| `clinicians.json` | `weeks`: shift codes from Monday to Sunday. With several weeks, they repeat in turn. `leave`: days off in every third month. "Dr." is only for doctors. |
| `reviews.json` | If you change a rating, also change `averageRating` and `reviewCount` in `assets/data/facilities.json`. The script stops if they differ. |
| `referrals.json` | Dates are counted back from the day you run it. |
| `holidays.json` | See below. |

### Holidays

Good Friday, Easter Monday and Farmers' Day (the first Friday in December) are worked out by the script. `holidays.json` holds the rest:

- `fixed`: the same date every year, as month-day.
- `moon`: Eid-ul-Fitr, Shaqq Day (the day after it) and Eid-ul-Adha. **The 2027 dates are estimates** and can be a day out. Correct them when the Ministry of the Interior announces the real ones, and add each new year.
- `moved`: since 2025 a holiday in the middle of the week can be observed on another day. Constitution Day 2026 moved from Wednesday to Friday, for example. The script does not guess these. Add a line when one is announced: `{ "2026-01-07": "2026-01-09" }`.

Then run the seed again.

If you delete an entry or change its `id`, the old document stays in Firestore. Delete it in the console, or restart the emulator.

All of this data is invented. Do not write that in the data itself, because the app shows this text.
