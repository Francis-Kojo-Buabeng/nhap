import { buildDocuments } from './documents.js';
import { UsageError } from './target.js';

// Emulator only. On a real project, use an account made in the app.
export const TEST_PATIENT = {
  uid: 'testpatient',
  email: 'patient@example.com',
  password: 'patient-123',
  displayName: 'Ama Mensah',
};

const MAX_BATCH = 400; // Firestore allows 500 writes in one batch.

/** Writes everything. Safe to run again: the document IDs never change. */
export async function seed({ db, auth }, { isReal, patientUid, now = new Date() }) {
  if (isReal && !patientUid) {
    throw new UsageError('A real project needs --patient-uid <uid of a test account>.');
  }
  const uid = patientUid ?? TEST_PATIENT.uid;
  // Build first, so a mistake in the data stops the run before anything is written.
  const documents = buildDocuments({ now, patientUid: uid });
  if (patientUid) {
    await requireAccount(auth, patientUid);
  } else {
    await createTestPatient({ db, auth });
  }

  for (let start = 0; start < documents.length; start += MAX_BATCH) {
    const batch = db.batch();
    for (const { path, data } of documents.slice(start, start + MAX_BATCH)) {
      batch.set(db.doc(path), data);
    }
    await batch.commit();
  }
  return { patientUid: uid, documents };
}

async function requireAccount(auth, uid) {
  try {
    await auth.getUser(uid);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
    throw new UsageError(`No account has the uid "${uid}". Sign up in the app first.`);
  }
}

async function createTestPatient({ db, auth }) {
  try {
    await auth.createUser(TEST_PATIENT);
  } catch (error) {
    // Already there from an earlier run.
    if (error.code !== 'auth/uid-already-exists') throw error;
  }
  const profile = db.doc(`users/${TEST_PATIENT.uid}`);
  if ((await profile.get()).exists) return; // Keep changes made in the app.
  await profile.set({
    fullName: TEST_PATIENT.displayName,
    email: TEST_PATIENT.email,
    preferredLanguage: 'en',
    createdAt: new Date(),
  });
}
