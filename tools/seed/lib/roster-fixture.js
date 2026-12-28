// The seed rosters as text for the Dart tests: see ../write-roster-fixture.js.

import { buildDocuments } from './documents.js';

export const FIXTURE_URL = new URL('../../../test/fixtures/seed_rosters.json', import.meta.url);

// Fixed, so the file changes only when the seed data does.
const NOW = new Date('2026-12-26T09:00:00Z');

export function rosterFixture() {
  const documents = buildDocuments({ now: NOW, patientUid: 'nobody' });
  const clinicians = documents
    .filter(({ path }) => /^clinicians\/[^/]+$/.test(path))
    .map(({ path, data }) => ({
      id: path.split('/')[1],
      facilityId: data.facilityId,
      departmentName: data.departmentName,
      // "2026-12": "WD MS OF ...", starting on the 1st.
      months: Object.fromEntries(
        documents
          .filter((shifts) => shifts.path.startsWith(`${path}/shifts/`))
          .map(({ data: { monthKey, dailyCodes } }) => [
            monthKey,
            Object.keys(dailyCodes).sort().map((day) => dailyCodes[day]).join(' '),
          ]),
      ),
    }));
  return `${JSON.stringify(clinicians, null, 1)}\n`;
}
