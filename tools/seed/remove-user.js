// Removes one test user's account and data, including referrals. See README.md.

import { parseArgs } from 'node:util';
import { removeUser } from './lib/remove-user.js';
import { chooseTarget, connect, runCommand, TARGET_OPTIONS } from './lib/target.js';

await runCommand(async () => {
  const { values } = parseArgs({
    options: { ...TARGET_OPTIONS, uid: { type: 'string' } },
  });
  const target = chooseTarget(values);
  const removed = await removeUser(await connect(target), values.uid);
  console.log(`Removed from ${target.isReal ? 'REAL project' : 'emulator'} "${target.projectId}":`);
  console.table(removed);
});
