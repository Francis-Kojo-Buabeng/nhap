import { UsageError } from './target.js';

/**
 * Removes one user's account and every document of theirs. Safe to run again, and
 * after the user has deleted their own account in the app.
 *
 * New collection with personal data (the forum, for example)? Add it here.
 */
export async function removeUser({ db, auth }, uid) {
  // Chat IDs are {uid}_{clinicianId}, so "_" in a uid could match someone else's.
  if (!/^[A-Za-z0-9-]{1,128}$/.test(uid ?? '')) {
    throw new UsageError('Give the user with --uid <uid>, using letters, digits and "-" only.');
  }

  const removed = { chats: 0, appointments: 0, referrals: 0, reviews: 0, profile: 0 };

  // listDocuments also finds a chat that is gone but still has messages.
  // recursiveDelete then removes the messages with it.
  for (const thread of await db.collection('consultation_threads').listDocuments()) {
    if (thread.id.split('_')[0] !== uid) continue;
    await db.recursiveDelete(thread);
    removed.chats++;
  }

  for (const name of ['appointments', 'referrals']) {
    const found = await db.collection(name).where('patientUid', '==', uid).get();
    for (const { ref } of found.docs) await ref.delete();
    removed[name] = found.size;
  }

  const single = async (ref) => {
    const { exists } = await ref.get();
    if (exists) await ref.delete();
    return exists ? 1 : 0;
  };
  // One review per facility, with the uid as its ID, so no extra index is needed.
  for (const facility of await db.collection('facilities').listDocuments()) {
    removed.reviews += await single(facility.collection('reviews').doc(uid));
  }
  removed.profile = await single(db.doc(`users/${uid}`));

  // Last, so that a failure above can be fixed by running this again.
  try {
    await auth.deleteUser(uid);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
  }
  return removed;
}
