// Copies the seed rosters into a file that the Dart tests can read, so the
// booking guard is tested on the same days patients see. Run it after changing
// data/clinicians.json: npm --prefix tools/seed run roster-fixture

import { writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { FIXTURE_URL, rosterFixture } from './lib/roster-fixture.js';

writeFileSync(FIXTURE_URL, rosterFixture());
console.log(`Wrote ${fileURLToPath(FIXTURE_URL)}`);
