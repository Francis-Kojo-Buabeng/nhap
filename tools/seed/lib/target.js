// Decides where a command writes: the emulator, unless a real project is clearly
// asked for. Both commands go through here.

import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';

export const DEMO_PROJECT = 'demo-nhap';

const LOCAL_ADDRESS = /^(localhost|127\.0\.0\.1|\[::1\]):\d+$/;

/** An expected problem. The commands show its message without a stack trace. */
export class UsageError extends Error {}

/** The options that both commands share, for `parseArgs`. */
export const TARGET_OPTIONS = {
  project: { type: 'string' },
  'allow-real-project': { type: 'boolean', default: false },
};

export function chooseTarget(options, env = process.env) {
  const projectId = options.project ?? DEMO_PROJECT;
  // Firebase reserves the "demo-" prefix for the emulator: no real project has it.
  const isDemo = projectId.startsWith('demo-');

  if (options['allow-real-project']) {
    if (isDemo) {
      throw new UsageError('--allow-real-project also needs --project <real project id>.');
    }
    // With these set, the Admin SDK would quietly write to the emulator instead.
    if (env.FIRESTORE_EMULATOR_HOST || env.FIREBASE_AUTH_EMULATOR_HOST) {
      throw new UsageError(
        'Unset FIRESTORE_EMULATOR_HOST and FIREBASE_AUTH_EMULATOR_HOST to use a real project.',
      );
    }
    return { projectId, isReal: true };
  }

  if (!isDemo) {
    throw new UsageError(
      `Refused: "${projectId}" is a real project. Add --allow-real-project if you mean it.`,
    );
  }
  const firestoreHost = env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080';
  const authHost = env.FIREBASE_AUTH_EMULATOR_HOST || '127.0.0.1:9099';
  for (const host of [firestoreHost, authHost]) {
    if (!LOCAL_ADDRESS.test(host)) {
      throw new UsageError(`Refused: the emulator address "${host}" is not on this computer.`);
    }
  }
  return { projectId, isReal: false, firestoreHost, authHost };
}

export async function connect(target) {
  if (!target.isReal) {
    // The Admin SDK reads these two variables to find the emulators.
    process.env.FIRESTORE_EMULATOR_HOST = target.firestoreHost;
    process.env.FIREBASE_AUTH_EMULATOR_HOST = target.authHost;
    // Check first: the SDK retries for a long time when nothing answers.
    await Promise.all([target.firestoreHost, target.authHost].map(checkIsRunning));
  }
  const app = initializeApp({
    projectId: target.projectId,
    ...(target.isReal && { credential: applicationDefault() }),
  });
  return { db: getFirestore(app), auth: getAuth(app) };
}

async function checkIsRunning(host) {
  try {
    await fetch(`http://${host}/`);
  } catch {
    throw new UsageError(
      `No emulator at ${host}. Start it with: npm --prefix firebase/emulator_tests run emulators`,
    );
  }
}

/** Runs a command, and turns an expected problem into one clear line. */
export async function runCommand(command) {
  try {
    await command();
  } catch (error) {
    const isExpected = error instanceof UsageError || error.code?.startsWith?.('ERR_PARSE_ARGS');
    console.error(isExpected ? error.message : error);
    process.exitCode = 1;
  }
}
