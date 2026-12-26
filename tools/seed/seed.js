// Fills Firestore with the prototype's data. See README.md.

import { parseArgs } from 'node:util';
import { seed, TEST_PATIENT } from './lib/seed.js';
import { chooseTarget, connect, runCommand, TARGET_OPTIONS } from './lib/target.js';

await runCommand(async () => {
  const { values } = parseArgs({
    options: { ...TARGET_OPTIONS, 'patient-uid': { type: 'string' } },
  });
  const target = chooseTarget(values);
  const { patientUid, documents } = await seed(await connect(target), {
    isReal: target.isReal,
    patientUid: values['patient-uid'],
  });

  const counts = {};
  for (const { path } of documents) {
    // "facilities/x/reviews/y" is counted under "reviews".
    const collection = path.split('/').at(-2);
    counts[collection] = (counts[collection] ?? 0) + 1;
  }
  console.log(`Seeded ${target.isReal ? 'REAL project' : 'emulator'} "${target.projectId}":`);
  console.table(counts);
  console.log(`${documents.length} writes. The referrals belong to ${patientUid}.`);
  if (patientUid === TEST_PATIENT.uid) {
    console.log(`Sign in with ${TEST_PATIENT.email} and ${TEST_PATIENT.password}.`);
  }
});
