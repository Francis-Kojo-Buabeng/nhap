// Tests for the seed script in tools/seed/. Run with `npm test` in this folder.

import assert from 'node:assert/strict';
import { execFile } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { after, before, describe, test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, doc, getDoc, getDocs, query, setLogLevel, where } from 'firebase/firestore';
import { buildDocuments } from '../../tools/seed/lib/documents.js';
import { holidaysIn } from '../../tools/seed/lib/holidays.js';
import { removeUser } from '../../tools/seed/lib/remove-user.js';
import { FIXTURE_URL, rosterFixture } from '../../tools/seed/lib/roster-fixture.js';
import { monthCodes, ON_DUTY_CODES, rosterMonths, SHIFT_CODES } from '../../tools/seed/lib/roster.js';
import { seed, TEST_PATIENT } from '../../tools/seed/lib/seed.js';
import { chooseTarget, connect } from '../../tools/seed/lib/target.js';

const NOW = new Date('2026-12-26T09:00:00Z');
const PATIENT = TEST_PATIENT.uid;
const EXPECTED = {
  facilities: 6,
  service_schedules: 266,
  reviews: 27,
  clinicians: 34,
  shifts: 102, // 34 clinicians x 3 months.
  knowledge_packs: 15,
  app_config: 1,
  referrals: 6,
  users: 1,
};

const build = (now = NOW) => buildDocuments({ now, patientUid: PATIENT });
const collectionOf = (path) => path.split('/').at(-2);
const only = (documents, name) => documents.filter(({ path }) => collectionOf(path) === name);

describe('seed data', () => {
  const documents = build();
  const facilities = new Map(only(documents, 'facilities').map(({ path, data }) => [path.split('/')[1], data]));

  test('documents have exactly the fields in the schema', () => {
    const fields = {
      service_schedules: 'departmentName dayOfWeek endTime estimatedCostGhs iconKey nhisCovered operationalStatus serviceName startTime updatedAt',
      reviews: 'comment createdAt patientName patientUid rating',
      clinicians: 'acceptingTeleconsults avatarUrl bio departmentName facilityId facilityName fullName roleTitle specialty updatedAt',
      shifts: 'dailyCodes monthKey updatedAt',
      referrals: 'createdAt departmentName destinationFacilityId destinationFacilityName patientUid reasonPlain referringFacilityId referringFacilityName status updatedAt urgency',
    };
    for (const [name, expected] of Object.entries(fields)) {
      for (const { path, data } of only(documents, name)) {
        assert.deepEqual(Object.keys(data).sort(), expected.split(' ').sort(), path);
      }
    }
  });

  test('every date is a real date', () => {
    for (const { path, data } of documents) {
      for (const field of ['updatedAt', 'createdAt']) {
        if (field in data) assert.ok(data[field] instanceof Date && !isNaN(data[field]), path);
      }
    }
  });

  test('services are open only while their facility is open', () => {
    for (const { path, data } of only(documents, 'service_schedules')) {
      const hours = facilities
        .get(path.split('/')[1])
        .openingHours.find(({ dayOfWeek }) => dayOfWeek === data.dayOfWeek);
      assert.ok(hours, path);
      assert.ok(data.startTime < data.endTime, path);
      assert.ok(data.startTime >= hours.startTime && data.endTime <= hours.endTime, path);
    }
  });

  test('every department has a service', () => {
    for (const [id, { departments }] of facilities) {
      const offered = only(documents, 'service_schedules')
        .filter(({ path }) => path.split('/')[1] === id)
        .map(({ data }) => data.departmentName);
      assert.deepEqual(new Set(offered), new Set(departments.map(({ label }) => label)), id);
    }
  });

  test('NHIS cover: items on the exclusion list and unaccredited facilities have none', () => {
    const excluded = /medical examination|glasses|dentures/i;
    for (const { path, data } of only(documents, 'service_schedules')) {
      const { nhisAccredited } = facilities.get(path.split('/')[1]);
      assert.equal(data.nhisCovered, nhisAccredited && !excluded.test(data.serviceName), path);
      assert.ok(data.estimatedCostGhs > 0, path);
    }
  });

  test('"Dr." is used for doctors, and only for doctors', () => {
    const doctors = ['Medical officer', 'Specialist doctor', 'Dental surgeon'];
    for (const { path, data } of only(documents, 'clinicians')) {
      assert.equal(data.fullName.startsWith('Dr. '), doctors.includes(data.roleTitle), path);
    }
  });

  test('a referral can be booked: the department has a service at the destination', () => {
    for (const { path, data } of only(documents, 'referrals')) {
      assert.ok(
        only(documents, 'service_schedules').some(
          (service) =>
            service.path.startsWith(`facilities/${data.destinationFacilityId}/`) &&
            service.data.departmentName === data.departmentName,
        ),
        path,
      );
    }
  });

  test('no text breaks the wording rules', () => {
    const banned = /\b(demo|sample|simulated|co-?pay(ment)?)\b/i;
    for (const { path, data } of documents) {
      assert.doesNotMatch(JSON.stringify(data), banned, path);
    }
  });
});

describe('rosters', () => {
  test('cover the current month and the next two, across a new year', () => {
    assert.deepEqual(rosterMonths(NOW), ['2026-12', '2027-01', '2027-02']);
    assert.deepEqual(rosterMonths(new Date('2027-01-31T23:59:59Z')), ['2027-01', '2027-02', '2027-03']);
  });

  test('have a code for every day, leap years included', () => {
    const clinician = { weeks: ['MS MS MS MS MS OF OF'] };
    assert.equal(Object.keys(monthCodes(clinician, '2027-02', new Set())).length, 28);
    assert.equal(Object.keys(monthCodes(clinician, '2028-02', new Set())).length, 29);
  });

  test('start each week on Monday, and use HO and LV', () => {
    const clinician = {
      weeks: ['WD MS AS NS NA OF OF'],
      leave: { monthOfThree: 0, from: 28, to: 31 },
    };
    const codes = monthCodes(clinician, '2026-12', new Set(['2026-12-25']));
    // 21 December 2026 is a Monday.
    const week = ['21', '22', '23', '24', '25', '26', '27', '28'].map((day) => codes[day]);
    assert.deepEqual(week, ['WD', 'MS', 'AS', 'NS', 'HO', 'OF', 'OF', 'LV']);
  });

  // Two years of possible run dates.
  const runDates = Array.from({ length: 24 }, (_, month) => new Date(Date.UTC(2026, 11 + month, 15)));

  test('use all 8 codes, whatever month the script runs in', () => {
    for (const date of runDates) {
      const used = only(build(date), 'shifts').flatMap(({ data }) => Object.values(data.dailyCodes));
      assert.deepEqual([...new Set(used)].sort(), [...SHIFT_CODES].sort(), date.toISOString());
    }
  });

  test('match the copy that the Dart booking tests read', () => {
    assert.equal(
      readFileSync(FIXTURE_URL, 'utf8').replaceAll('\r\n', '\n'),
      rosterFixture(),
      'Run: npm --prefix tools/seed run roster-fixture',
    );
  });

  test('always include days with no clinician, but never in an emergency unit', () => {
    for (const date of runDates) {
      const documents = build(date);
      // "facility, department" -> month -> day -> how many are on duty.
      const onDuty = {};
      for (const { path, data } of only(documents, 'shifts')) {
        const clinician = documents.find((other) => other.path === path.split('/shifts/')[0]).data;
        const unit = `${clinician.facilityId}, ${clinician.departmentName}`;
        for (const [day, code] of Object.entries(data.dailyCodes)) {
          const key = `${data.monthKey}-${day}`;
          onDuty[unit] ??= {};
          onDuty[unit][key] = (onDuty[unit][key] ?? 0) + (ON_DUTY_CODES.includes(code) ? 1 : 0);
        }
      }
      const emptyDays = (unit) => Object.keys(onDuty[unit]).filter((day) => onDuty[unit][day] === 0);
      for (const unit of Object.keys(onDuty).filter((name) => name.endsWith(', Emergency'))) {
        assert.deepEqual(emptyDays(unit), [], unit);
      }
      // The eye clinic opens Monday to Friday, so this needs the booking warning.
      const isWeekday = (day) => ![0, 6].includes(new Date(day).getUTCDay());
      assert.ok(emptyDays('knust_hospital, Eye care').some(isWeekday), date.toISOString());
    }
  });
});

describe('holidays', () => {
  const none = { fixed: [], moon: [], moved: {} };

  test('Good Friday, Easter Monday and Farmers\' Day are worked out for each year', () => {
    const expected = {
      2024: ['2024-03-29', '2024-04-01', '2024-12-06'],
      2026: ['2026-04-03', '2026-04-06', '2026-12-04'],
      2027: ['2027-03-26', '2027-03-29', '2027-12-03'],
      2028: ['2028-04-14', '2028-04-17', '2028-12-01'], // 1 December is a Friday.
    };
    for (const [year, dates] of Object.entries(expected)) {
      assert.deepEqual([...holidaysIn(Number(year), none)], dates);
    }
  });

  test('Eid dates count only in their own year', () => {
    const data = { ...none, moon: ['2027-03-09'] };
    assert.ok(holidaysIn(2027, data).has('2027-03-09'));
    assert.equal(holidaysIn(2028, data).size, 3);
  });

  test('a moved holiday counts on the new day and not on the old one', () => {
    const data = { ...none, fixed: ['01-07'], moved: { '2026-01-07': '2026-01-09' } };
    assert.ok(holidaysIn(2026, data).has('2026-01-09'));
    assert.ok(!holidaysIn(2026, data).has('2026-01-07'));
    assert.ok(holidaysIn(2027, data).has('2027-01-07'));
  });

  test('clinics close on them, and emergency units do not', () => {
    const shifts = only(build(new Date('2027-03-01T09:00:00Z')), 'shifts');
    const codes = (id) =>
      shifts.find(({ path }) => path === `clinicians/${id}/shifts/2027-03`).data.dailyCodes;
    for (const day of ['09', '10', '26', '29']) {
      assert.equal(codes('knust_faustina_eshun')[day], 'HO');
      assert.notEqual(codes('knust_yaw_asante')[day], 'HO');
    }
  });
});

describe('choosing where to write', () => {
  const refused = (options, env = {}) => assert.throws(() => chooseTarget(options, env));
  const allow = { 'allow-real-project': true };

  test('the emulator is the default', () => {
    assert.deepEqual(chooseTarget({}, {}), {
      projectId: 'demo-nhap',
      isReal: false,
      firestoreHost: '127.0.0.1:8080',
      authHost: '127.0.0.1:9099',
    });
  });
  test('a real project is allowed with the flag', () => {
    assert.deepEqual(chooseTarget({ project: 'nhap-test', ...allow }, {}), {
      projectId: 'nhap-test',
      isReal: true,
    });
  });
  test('refused: a real project without the flag', () => refused({ project: 'nhap-test' }));
  test('refused: the flag without a project', () => refused(allow));
  test('refused: the flag while the emulator variables are set', () =>
    refused({ project: 'nhap-test', ...allow }, { FIRESTORE_EMULATOR_HOST: '127.0.0.1:8080' }));
  test('refused: an emulator address on another computer', () =>
    refused({}, { FIRESTORE_EMULATOR_HOST: 'example.com:8080' }));

  for (const command of ['seed.js', 'remove-user.js']) {
    test(`${command} stops with an error for a real project`, async () => {
      const script = fileURLToPath(new URL(`../../tools/seed/${command}`, import.meta.url));
      const { code, stderr } = await new Promise((resolve) =>
        execFile(process.execPath, [script, '--project', 'nhap-test'], (error, _, stderr) =>
          resolve({ code: error?.code, stderr }),
        ),
      );
      assert.equal(code, 1);
      assert.match(stderr, /^Refused: "nhap-test" is a real project/);
    });
  }
});

describe('with the emulators', () => {
  let env;
  let admin;

  // Every document, as { path: data }, found by walking down from the top.
  async function readAll(parent = admin.db) {
    const found = {};
    for (const child of await parent.listCollections()) {
      const snapshot = await child.get();
      for (const { ref } of snapshot.docs) Object.assign(found, await readAll(ref));
      for (const document of snapshot.docs) found[document.ref.path] = document.data();
    }
    return found;
  }

  const count = (all) => {
    const counts = {};
    for (const path of Object.keys(all)) {
      counts[collectionOf(path)] = (counts[collectionOf(path)] ?? 0) + 1;
    }
    return counts;
  };

  before(async () => {
    setLogLevel('silent');
    env = await initializeTestEnvironment({
      projectId: 'demo-nhap',
      firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
    });
    await env.clearFirestore();
    admin = await connect(chooseTarget({}));
    await seed(admin, { isReal: false, now: NOW });
  });
  after(async () => {
    await env.clearFirestore();
    await env.cleanup();
  });

  test('seeding writes the expected number of documents', async () => {
    assert.deepEqual(count(await readAll()), EXPECTED);
  });

  test('a second run changes nothing, and keeps edits to the profile', async () => {
    await admin.db.doc(`users/${PATIENT}`).update({ fullName: 'Ama Owusu' });
    const first = await readAll();
    await seed(admin, { isReal: false, now: NOW });
    assert.deepEqual(await readAll(), first);
  });

  test('a real project needs a patient, who must have an account', async () => {
    await assert.rejects(seed(admin, { isReal: true, now: NOW }), /--patient-uid/);
    await assert.rejects(
      seed(admin, { isReal: true, now: NOW, patientUid: 'nobody' }),
      /No account has the uid/,
    );
  });

  test('the test patient reads only their own referrals', async () => {
    await admin.db.doc('referrals/kofi_1').set({ patientUid: 'kofi' });
    const as = (uid) =>
      env.authenticatedContext(uid, { firebase: { sign_in_provider: 'password' } }).firestore();
    const patient = as(PATIENT);
    const referralsOf = (db, uid) =>
      getDocs(query(collection(db, 'referrals'), where('patientUid', '==', uid)));

    const own = await assertSucceeds(referralsOf(patient, PATIENT));
    assert.equal(own.size, EXPECTED.referrals);
    await assertFails(getDoc(doc(patient, 'referrals/kofi_1')));
    await assertFails(referralsOf(patient, 'kofi'));
    await assertFails(getDocs(collection(patient, 'referrals')));
    await assertFails(referralsOf(as('kofi'), PATIENT));
    await admin.db.doc('referrals/kofi_1').delete();
  });

  test("removing a user leaves nothing of theirs and nobody else's data changes", async () => {
    // The second uid starts with the first, so a careless match would delete it.
    const other = `${PATIENT}2`;
    const addPersonalData = async (uid) => {
      const save = (path, data = {}) => admin.db.doc(path).set({ patientUid: uid, ...data });
      await save(`appointments/${uid}-visit`);
      await save(`consultation_threads/${uid}_doc1`);
      await save(`consultation_threads/${uid}_doc1/messages/m1`);
      await save(`consultation_threads/${uid}_doc2/messages/m1`); // Its chat is missing.
      await save(`facilities/knust_hospital/reviews/${uid}`);
    };
    await admin.auth.createUser({ uid: other });
    await addPersonalData(other);
    await admin.db.doc(`users/${other}`).set({ fullName: 'Kofi' });
    await admin.db.doc(`referrals/${other}_1`).set({ patientUid: other });

    // readAll cannot see a chat that is missing, so check its message separately.
    const orphan = (uid) => admin.db.doc(`consultation_threads/${uid}_doc2/messages/m1`).get();

    const before = await readAll();
    await addPersonalData(PATIENT);

    const removed = await removeUser(admin, PATIENT);
    assert.deepEqual(removed, { chats: 2, appointments: 1, referrals: 6, reviews: 1, profile: 1 });

    const expected = Object.fromEntries(
      Object.entries(before).filter(
        ([path]) => path !== `users/${PATIENT}` && !path.startsWith(`referrals/${PATIENT}_`),
      ),
    );
    assert.deepEqual(await readAll(), expected);
    assert.equal((await orphan(PATIENT)).exists, false);
    assert.equal((await orphan(other)).exists, true);
    await assert.rejects(admin.auth.getUser(PATIENT), { code: 'auth/user-not-found' });
    await admin.auth.getUser(other);

    // Safe to run again, when the account is already gone.
    const again = await removeUser(admin, PATIENT);
    assert.ok(Object.values(again).every((number) => number === 0));
    await removeUser(admin, other);
  });

  test('refused: removing a user with a missing or unsafe uid', async () => {
    for (const uid of [undefined, '', 'a_b', 'a/b']) {
      await assert.rejects(removeUser(admin, uid), /--uid/);
    }
  });
});
