// Security rules tests. Run with `npm test` in this folder.
//
// Each denied case changes one thing in a document that is otherwise allowed, so
// it fails for the reason in its name.

import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  setLogLevel,
  Timestamp,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

const PAST = Timestamp.fromDate(new Date('2026-01-05T09:00:00Z'));
const REVIEWS = 'facilities/f1/reviews';
const THREAD = 'consultation_threads/ama_doc1';
const BLOCKED = 'consultation_threads/ama_doc2';
const KOFI_THREAD = 'consultation_threads/kofi_doc1';

let env;
let ama; // A registered patient.
let kofi; // Another registered patient.
let guest; // Signed in anonymously.
let stranger; // Not signed in.

// ----- Valid documents. Tests override one field at a time. -----

const profile = (changes) => ({
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  preferredLanguage: 'en',
  createdAt: serverTimestamp(),
  ...changes,
});

const appointment = (changes) => ({
  bookingReference: 'NHAP-8492',
  patientUid: 'ama',
  facilityId: 'f1',
  facilityName: 'KNUST Hospital',
  departmentName: 'General Outpatient Clinic',
  appointmentDate: '2026-11-20',
  timeSlot: '09:00 AM - 09:30 AM',
  nhisCovered: false,
  estimatedCostGhs: 50,
  status: 'PENDING',
  createdAt: serverTimestamp(),
  ...changes,
});

const thread = (changes) => ({
  patientUid: 'ama',
  patientName: 'Ama Mensah',
  clinicianId: 'doc1',
  clinicianName: 'Dr. Test',
  clinicianAvatarUrl: '',
  facilityId: 'f1',
  facilityName: 'KNUST Hospital',
  jitsiRoomName: 'nhap-0123456789abcdef0123',
  isBlockedByClinician: false,
  lastMessagePreview: '',
  lastMessageAt: serverTimestamp(),
  ...changes,
});

const message = (changes) => ({
  senderUid: 'ama',
  senderType: 'PATIENT',
  msgType: 'TEXT',
  bodyText: 'Hello',
  isRead: false,
  createdAt: serverTimestamp(),
  ...changes,
});

const voiceNote = (changes) =>
  message({
    msgType: 'VOICE_NOTE',
    bodyText: '',
    voiceNoteData: 'AAAA',
    mediaDurationSec: 5,
    ...changes,
  });

const review = (changes) => ({
  patientUid: 'ama',
  patientName: 'Ama Mensah',
  rating: 4,
  comment: 'Kind staff.',
  createdAt: serverTimestamp(),
  ...changes,
});

const without = (data, field) => {
  const { [field]: _, ...rest } = data;
  return rest;
};

// One denied test for each `name: attempt`.
function denies(cases) {
  for (const [name, attempt] of Object.entries(cases)) {
    test(`denied: ${name}`, () => assertFails(attempt()));
  }
}

// One allowed test for each `name: attempt`.
function allows(cases) {
  for (const [name, attempt] of Object.entries(cases)) {
    test(`allowed: ${name}`, () => assertSucceeds(attempt()));
  }
}

before(async () => {
  setLogLevel('silent'); // Denied writes are expected, so do not log each one.
  env = await initializeTestEnvironment({
    projectId: 'demo-nhap',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
  const as = (uid, provider) =>
    env
      .authenticatedContext(uid, { firebase: { sign_in_provider: provider } })
      .firestore();
  ama = as('ama', 'password');
  kofi = as('kofi', 'google.com');
  guest = as('guest', 'anonymous');
  stranger = env.unauthenticatedContext().firestore();
});

after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const batch = writeBatch(db);
    const seed = (path, data) => batch.set(doc(db, path), data);

    seed('users/ama', profile({ createdAt: PAST }));
    for (const status of ['PENDING', 'CONFIRMED', 'COMPLETED', 'CANCELLED']) {
      seed(`appointments/${status}`, appointment({ status, createdAt: PAST }));
    }
    seed(THREAD, thread({ lastMessageAt: PAST }));
    seed(`${THREAD}/messages/m1`, message({ createdAt: PAST }));
    seed(
      BLOCKED,
      thread({ clinicianId: 'doc2', isBlockedByClinician: true, lastMessageAt: PAST }),
    );
    seed(`${REVIEWS}/ama`, review({ createdAt: PAST }));
    seed('referrals/r1', { patientUid: 'ama', status: 'ISSUED', createdAt: PAST });

    seed('facilities/f1', { name: 'KNUST Hospital', averageRating: 4, reviewCount: 1 });
    seed('facilities/f1/service_schedules/s1', { serviceName: 'Check-up' });
    seed('clinicians/doc1', { fullName: 'Dr. Test' });
    seed('clinicians/doc1/shifts/2026-11', { monthKey: '2026-11' });
    seed('knowledge_packs/burns', { title: 'Burns' });
    seed('app_config/emergency_numbers', { numbers: [] });
    await batch.commit();
  });
});

describe('users', () => {
  const save = (db, uid, data) => setDoc(doc(db, 'users', uid), data);
  const edit = (db, data) => updateDoc(doc(db, 'users/ama'), data);

  allows({
    'read own profile': () => getDoc(doc(ama, 'users/ama')),
    'create own profile': () => save(kofi, 'kofi', profile()),
    'create with every optional field': () =>
      save(kofi, 'kofi', profile({ phoneNumber: '0240000000', nhisNumber: '123', fcmToken: 't' })),
    'edit own profile': () => edit(ama, { fullName: 'Ama Owusu', phoneNumber: '0240000000' }),
    'choose a planned language': () => edit(ama, { preferredLanguage: 'dag' }),
    'delete own profile': () => deleteDoc(doc(ama, 'users/ama')),
  });
  denies({
    "read another user's profile": () => getDoc(doc(kofi, 'users/ama')),
    'list all profiles': () => getDocs(collection(ama, 'users')),
    'read without signing in': () => getDoc(doc(stranger, 'users/ama')),
    'create a profile for someone else': () => save(ama, 'kofi', profile()),
    "edit another user's profile": () => edit(kofi, { fullName: 'Kofi' }),
    "delete another user's profile": () => deleteDoc(doc(kofi, 'users/ama')),
    'guest creates a profile': () => save(guest, 'guest', profile()),
    'unknown field': () => save(kofi, 'kofi', profile({ isAdmin: true })),
    'unknown field on edit': () => edit(ama, { isAdmin: true }),
    'missing name': () => save(kofi, 'kofi', without(profile(), 'fullName')),
    'removing a required field': () => edit(ama, { email: deleteField() }),
    'wrong type': () => edit(ama, { fullName: 5 }),
    'name too long': () => edit(ama, { fullName: 'a'.repeat(101) }),
    'invalid email': () => edit(ama, { email: 'not-an-email' }),
    'unknown language': () => edit(ama, { preferredLanguage: 'xx' }),
    'phone number too long': () => edit(ama, { phoneNumber: '0'.repeat(21) }),
    'NHIS number too long': () => edit(ama, { nhisNumber: '0'.repeat(31) }),
    'createdAt set by the device': () => save(kofi, 'kofi', profile({ createdAt: PAST })),
    'changing createdAt': () => edit(ama, { createdAt: serverTimestamp() }),
  });
});

describe('read-only collections', () => {
  const paths = [
    'facilities/f1',
    'facilities/f1/service_schedules/s1',
    'clinicians/doc1',
    'clinicians/doc1/shifts/2026-11',
    'knowledge_packs/burns',
    'app_config/emergency_numbers',
  ];
  for (const path of paths) {
    const parent = path.slice(0, path.lastIndexOf('/'));
    allows({
      [`patient reads ${path}`]: () => getDoc(doc(ama, path)),
      [`guest reads ${path}`]: () => getDoc(doc(guest, path)),
      [`guest lists ${parent}`]: () => getDocs(query(collection(guest, parent), limit(20))),
    });
    denies({
      [`read ${path} without signing in`]: () => getDoc(doc(stranger, path)),
      [`create in ${parent}`]: () => setDoc(doc(ama, parent, 'new'), { name: 'x' }),
      [`update ${path}`]: () => updateDoc(doc(ama, path), { name: 'x' }),
      [`delete ${path}`]: () => deleteDoc(doc(ama, path)),
    });
  }
  denies({
    'change a facility rating': () =>
      updateDoc(doc(ama, 'facilities/f1'), { averageRating: 5, reviewCount: 2 }),
    'read a collection that has no rule': () => getDoc(doc(ama, 'other/x')),
    'write a collection that has no rule': () => setDoc(doc(ama, 'other/x'), { a: 1 }),
  });
});

describe('reviews', () => {
  const save = (db, id, data) => setDoc(doc(db, REVIEWS, id), data);
  const byKofi = (changes) => review({ patientUid: 'kofi', ...changes });

  allows({
    'patient writes a review': () => save(kofi, 'kofi', byKofi()),
    'rating 1': () => save(kofi, 'kofi', byKofi({ rating: 1 })),
    'rating 5': () => save(kofi, 'kofi', byKofi({ rating: 5 })),
    'empty comment': () => save(kofi, 'kofi', byKofi({ comment: '' })),
    'replace own review': () => save(ama, 'ama', review({ rating: 2 })),
    'guest reads reviews, newest first': () =>
      getDocs(query(collection(guest, REVIEWS), orderBy('createdAt', 'desc'), limit(20))),
    'delete own review': () => deleteDoc(doc(ama, REVIEWS, 'ama')),
  });
  denies({
    'second review under another ID': () => save(ama, 'second', review()),
    "review under another patient's ID": () => save(ama, 'kofi', byKofi()),
    'review naming another patient': () => save(kofi, 'kofi', review()),
    "change another patient's review": () => save(kofi, 'ama', review()),
    "delete another patient's review": () => deleteDoc(doc(kofi, REVIEWS, 'ama')),
    'guest writes a review': () => save(guest, 'guest', review({ patientUid: 'guest' })),
    'write without signing in': () => save(stranger, 'kofi', byKofi()),
    'read without signing in': () => getDoc(doc(stranger, REVIEWS, 'ama')),
    'rating 0': () => save(kofi, 'kofi', byKofi({ rating: 0 })),
    'rating 6': () => save(kofi, 'kofi', byKofi({ rating: 6 })),
    'rating 4.5': () => save(kofi, 'kofi', byKofi({ rating: 4.5 })),
    'rating as text': () => save(kofi, 'kofi', byKofi({ rating: '5' })),
    'changing the rating to 6': () => updateDoc(doc(ama, REVIEWS, 'ama'), { rating: 6, createdAt: serverTimestamp() }),
    'comment too long': () => save(kofi, 'kofi', byKofi({ comment: 'a'.repeat(1001) })),
    'unknown field': () => save(kofi, 'kofi', byKofi({ verified: true })),
    'createdAt set by the device': () => save(kofi, 'kofi', byKofi({ createdAt: PAST })),
  });
});

describe('appointments', () => {
  const create = (db, data) => setDoc(doc(db, 'appointments/new'), data);
  const change = (db, id, data) => updateDoc(doc(db, 'appointments', id), data);
  const cancel = (db, id) => change(db, id, { status: 'CANCELLED' });
  const list = (db, uid) =>
    getDocs(
      query(
        collection(db, 'appointments'),
        where('patientUid', '==', uid),
        orderBy('appointmentDate', 'desc'),
        limit(20),
      ),
    );

  allows({
    'create a PENDING request': () => create(ama, appointment()),
    'create with every optional field': () =>
      create(ama, appointment({ clinicianId: 'doc1', clinicianName: 'Dr. Test', reason: 'Check-up' })),
    'create with a service name': () =>
      create(ama, appointment({ serviceName: 'Outpatient clinic' })),
    'read own': () => getDoc(doc(ama, 'appointments/PENDING')),
    'list own': () => list(ama, 'ama'),
    'cancel own PENDING': () => cancel(ama, 'PENDING'),
    'cancel own CONFIRMED': () => cancel(ama, 'CONFIRMED'),
    'delete own': () => deleteDoc(doc(ama, 'appointments/COMPLETED')),
  });
  denies({
    "read another patient's": () => getDoc(doc(kofi, 'appointments/PENDING')),
    "list another patient's": () => list(kofi, 'ama'),
    'list everyone': () => getDocs(collection(ama, 'appointments')),
    "cancel another patient's": () => cancel(kofi, 'PENDING'),
    "delete another patient's": () => deleteDoc(doc(kofi, 'appointments/PENDING')),
    'create for another patient': () => create(kofi, appointment()),
    'guest creates one': () => create(guest, appointment({ patientUid: 'guest' })),
    'create without signing in': () => create(stranger, appointment()),
    'create as CONFIRMED': () => create(ama, appointment({ status: 'CONFIRMED' })),
    'create with an unknown status': () => create(ama, appointment({ status: 'BOOKED' })),
    'change PENDING to CONFIRMED': () => change(ama, 'PENDING', { status: 'CONFIRMED' }),
    'change PENDING to COMPLETED': () => change(ama, 'PENDING', { status: 'COMPLETED' }),
    'change to an unknown status': () => change(ama, 'PENDING', { status: 'BOOKED' }),
    'cancel a COMPLETED one': () => cancel(ama, 'COMPLETED'),
    'reopen a CANCELLED one': () => change(ama, 'CANCELLED', { status: 'PENDING' }),
    'change the service': () => change(ama, 'PENDING', { serviceName: 'Eye test' }),
    'change the date': () => change(ama, 'PENDING', { appointmentDate: '2026-12-01' }),
    'change the date while cancelling': () =>
      change(ama, 'PENDING', { status: 'CANCELLED', appointmentDate: '2026-12-01' }),
    'give it to another patient while cancelling': () =>
      change(ama, 'PENDING', { status: 'CANCELLED', patientUid: 'kofi' }),
    'missing field': () => create(ama, without(appointment(), 'facilityName')),
    'unknown field': () => create(ama, appointment({ diagnosis: 'x' })),
    'date in another format': () => create(ama, appointment({ appointmentDate: '20/11/2026' })),
    'month 13': () => create(ama, appointment({ appointmentDate: '2026-13-01' })),
    'negative cost': () => create(ama, appointment({ estimatedCostGhs: -1 })),
    'cost as text': () => create(ama, appointment({ estimatedCostGhs: '50' })),
    'service name too long': () => create(ama, appointment({ serviceName: 'a'.repeat(201) })),
    'service name empty': () => create(ama, appointment({ serviceName: '' })),
    'service name as a number': () => create(ama, appointment({ serviceName: 5 })),
    'reason too long': () => create(ama, appointment({ reason: 'a'.repeat(1001) })),
    'createdAt set by the device': () => create(ama, appointment({ createdAt: PAST })),
  });
});

describe('consultation_threads', () => {
  const create = (db, id, data) => setDoc(doc(db, 'consultation_threads', id), data);
  const change = (db, path, data) => updateDoc(doc(db, path), data);
  const preview = { lastMessagePreview: 'Hello', lastMessageAt: serverTimestamp() };
  const byKofi = (changes) => thread({ patientUid: 'kofi', ...changes });
  const list = (db, uid) =>
    getDocs(
      query(
        collection(db, 'consultation_threads'),
        where('patientUid', '==', uid),
        orderBy('lastMessageAt', 'desc'),
        limit(20),
      ),
    );

  allows({
    'create own': () => create(kofi, 'kofi_doc1', byKofi()),
    'read own': () => getDoc(doc(ama, THREAD)),
    'read own while blocked': () => getDoc(doc(ama, BLOCKED)),
    'check for own thread that does not exist': () => getDoc(doc(kofi, KOFI_THREAD)),
    'list own': () => list(ama, 'ama'),
    'update the preview': () => change(ama, THREAD, preview),
    'delete own': () => deleteDoc(doc(ama, THREAD)),
    'delete own while blocked': () => deleteDoc(doc(ama, BLOCKED)),
  });
  denies({
    "read another patient's": () => getDoc(doc(kofi, THREAD)),
    "list another patient's": () => list(kofi, 'ama'),
    'list everyone': () => getDocs(collection(ama, 'consultation_threads')),
    "update another patient's": () => change(kofi, THREAD, preview),
    "delete another patient's": () => deleteDoc(doc(kofi, THREAD)),
    'create with a random ID': () => create(kofi, 'random', byKofi()),
    'create with an ID that adds to the right one': () => create(kofi, 'kofi_doc1_2', byKofi()),
    "create under another patient's ID": () => create(kofi, 'ama_doc3', byKofi({ clinicianId: 'doc3' })),
    'create for another patient': () => create(kofi, 'ama_doc3', thread({ clinicianId: 'doc3' })),
    'guest creates one': () => create(guest, 'guest_doc1', thread({ patientUid: 'guest' })),
    'create already blocked': () => create(kofi, 'kofi_doc1', byKofi({ isBlockedByClinician: true })),
    'unblock': () => change(ama, BLOCKED, { isBlockedByClinician: false }),
    'unblock while updating the preview': () =>
      change(ama, BLOCKED, { ...preview, isBlockedByClinician: false }),
    'unblock by replacing the thread': () =>
      create(ama, 'ama_doc2', thread({ clinicianId: 'doc2' })),
    'change the blocked flag on an open thread': () =>
      change(ama, THREAD, { ...preview, isBlockedByClinician: true }),
    'update the preview while blocked': () => change(ama, BLOCKED, preview),
    'change the clinician name': () =>
      change(ama, THREAD, { ...preview, clinicianName: 'Dr. Other' }),
    'preview too long': () => change(ama, THREAD, { ...preview, lastMessagePreview: 'a'.repeat(201) }),
    'preview time set by the device': () => change(ama, THREAD, { ...preview, lastMessageAt: PAST }),
    'short room name': () => create(kofi, 'kofi_doc1', byKofi({ jitsiRoomName: 'room1' })),
    'missing field': () => create(kofi, 'kofi_doc1', without(byKofi(), 'facilityId')),
    'unknown field': () => create(kofi, 'kofi_doc1', byKofi({ diagnosis: 'x' })),
  });
});

describe('messages', () => {
  const send = (db, path, data) => setDoc(doc(db, path, 'messages/new'), data);

  allows({
    'send text': () => send(ama, THREAD, message()),
    'send a voice note': () => send(ama, THREAD, voiceNote()),
    'send the largest voice note': () =>
      send(ama, THREAD, voiceNote({ voiceNoteData: 'A'.repeat(700000) })),
    'send a video call invite': () =>
      send(ama, THREAD, message({ msgType: 'VIDEO_CALL_INVITE', bodyText: '' })),
    'create a thread and its first message together': () => {
      const batch = writeBatch(kofi);
      batch.set(doc(kofi, KOFI_THREAD), thread({ patientUid: 'kofi' }));
      batch.set(doc(kofi, KOFI_THREAD, 'messages/new'), message({ senderUid: 'kofi' }));
      return batch.commit();
    },
    'read own, newest first': () =>
      getDocs(query(collection(ama, THREAD, 'messages'), orderBy('createdAt', 'desc'), limit(30))),
    'delete own': () => deleteDoc(doc(ama, THREAD, 'messages/m1')),
    'delete a clinician message in own thread': async () => {
      await env.withSecurityRulesDisabled((context) =>
        send(context.firestore(), THREAD, message({ senderUid: 'doc1', senderType: 'CLINICIAN' })),
      );
      return deleteDoc(doc(ama, THREAD, 'messages/new'));
    },
  });
  denies({
    'send in a blocked thread': () => send(ama, BLOCKED, message()),
    'send in a thread that does not exist': () =>
      send(kofi, KOFI_THREAD, message({ senderUid: 'kofi' })),
    "send in another patient's thread": () => send(kofi, THREAD, message({ senderUid: 'kofi' })),
    "read another patient's": () => getDoc(doc(kofi, THREAD, 'messages/m1')),
    "list another patient's": () => getDocs(collection(kofi, THREAD, 'messages')),
    "delete another patient's": () => deleteDoc(doc(kofi, THREAD, 'messages/m1')),
    'edit the text': () => updateDoc(doc(ama, THREAD, 'messages/m1'), { bodyText: 'Changed' }),
    'mark as read': () => updateDoc(doc(ama, THREAD, 'messages/m1'), { isRead: true }),
    'send as CLINICIAN': () => send(ama, THREAD, message({ senderType: 'CLINICIAN' })),
    'send as another user': () => send(ama, THREAD, message({ senderUid: 'doc1' })),
    'unknown type': () => send(ama, THREAD, message({ msgType: 'IMAGE' })),
    'empty text': () => send(ama, THREAD, message({ bodyText: '' })),
    'text too long': () => send(ama, THREAD, message({ bodyText: 'a'.repeat(4001) })),
    'text with audio attached': () => send(ama, THREAD, message({ voiceNoteData: 'AAAA' })),
    'voice note without audio': () => send(ama, THREAD, without(voiceNote(), 'voiceNoteData')),
    'voice note too large': () =>
      send(ama, THREAD, voiceNote({ voiceNoteData: 'A'.repeat(700001) })),
    'voice note too long': () => send(ama, THREAD, voiceNote({ mediaDurationSec: 301 })),
    'unknown field': () => send(ama, THREAD, message({ diagnosis: 'x' })),
    'createdAt set by the device': () => send(ama, THREAD, message({ createdAt: PAST })),
  });
});

describe('referrals', () => {
  const list = (db, uid) =>
    getDocs(
      query(
        collection(db, 'referrals'),
        where('patientUid', '==', uid),
        orderBy('createdAt', 'desc'),
        limit(20),
      ),
    );

  allows({
    'read own': () => getDoc(doc(ama, 'referrals/r1')),
    'list own': () => list(ama, 'ama'),
  });
  denies({
    "read another patient's": () => getDoc(doc(kofi, 'referrals/r1')),
    "list another patient's": () => list(kofi, 'ama'),
    'list everyone': () => getDocs(collection(ama, 'referrals')),
    'guest reads one': () => getDoc(doc(guest, 'referrals/r1')),
    'read without signing in': () => getDoc(doc(stranger, 'referrals/r1')),
    'create for yourself': () => setDoc(doc(ama, 'referrals/new'), { patientUid: 'ama' }),
    'edit own': () => updateDoc(doc(ama, 'referrals/r1'), { status: 'ACCEPTED' }),
    'delete own': () => deleteDoc(doc(ama, 'referrals/r1')),
  });
});
