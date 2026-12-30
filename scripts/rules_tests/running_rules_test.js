'use strict';

// Firestore rules tests for Running Programs.
// Run through the emulator (does not touch production):
//   firebase emulators:exec --only firestore "npm --prefix scripts/rules_tests test"

const fs = require('fs');
const path = require('path');
const assert = require('assert');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');
const {
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
  collection,
  getDocs,
  Timestamp,
} = require('firebase/firestore');

const PROJECT_ID = 'resolve-rules-test';
const RULES = fs.readFileSync(
  path.resolve(__dirname, '../../firestore.rules'),
  'utf8',
);

const NOW = Timestamp.fromDate(new Date('2026-01-01T10:00:00Z'));
const LATER = Timestamp.fromDate(new Date('2026-01-02T10:00:00Z'));

function emulatorParams() {
  const hostEnv = process.env.FIRESTORE_EMULATOR_HOST;
  if (!hostEnv) return { host: '127.0.0.1', port: 8080 };
  const index = hostEnv.lastIndexOf(':');
  if (index === -1) return { host: hostEnv, port: 8080 };
  return {
    host: hostEnv.slice(0, index),
    port: Number(hostEnv.slice(index + 1)),
  };
}

function validProgress(programId = 'run_c25k', overrides = {}) {
  return {
    programId,
    startedAt: NOW,
    completedSessions: {},
    updatedAt: NOW,
    ...overrides,
  };
}

function validActive(programId = 'run_c25k', overrides = {}) {
  return {
    programId,
    updatedAt: NOW,
    ...overrides,
  };
}

async function main() {
  const { host, port } = emulatorParams();
  const env = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: { host, port, rules: RULES },
  });

  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  const anon = env.unauthenticatedContext().firestore();

  const catalogDoc = (db, id = 'run_c25k') =>
    doc(db, 'running_programs', id);
  const progressDoc = (db, uid, programId = 'run_c25k') =>
    doc(db, 'users', uid, 'running_progress', programId);
  const activeDoc = (db, uid, docId = 'current') =>
    doc(db, 'users', uid, 'running_active', docId);

  let passed = 0;
  async function check(name, callback) {
    try {
      await callback();
      passed++;
      console.log(`  ok - ${name}`);
    } catch (error) {
      console.error(`  FAIL - ${name}`);
      throw error;
    }
  }

  try {
    await env.clearFirestore();

    // Seed the catalog the way the admin script does (rules bypassed).
    await env.withSecurityRulesDisabled(async (context) => {
      await setDoc(catalogDoc(context.firestore()), {
        title: 'Couch to 5K',
        level: 'beginner',
        weeks: 9,
        daysPerWeek: 3,
        schedule: [],
      });
    });

    console.log('running_programs catalog');
    await check('signed-in user can read a catalog program', () =>
      assertSucceeds(getDoc(catalogDoc(alice))),
    );
    await check('signed-in user can list the catalog', () =>
      assertSucceeds(getDocs(collection(alice, 'running_programs'))),
    );
    await check('signed-out user cannot read the catalog', () =>
      assertFails(getDoc(catalogDoc(anon))),
    );
    await check('signed-out user cannot list the catalog', () =>
      assertFails(getDocs(collection(anon, 'running_programs'))),
    );
    await check('signed-in user cannot create a catalog program', () =>
      assertFails(setDoc(catalogDoc(alice, 'run_new'), { title: 'Injected' })),
    );
    await check('signed-in user cannot update a catalog program', () =>
      assertFails(setDoc(catalogDoc(alice), { title: 'Tampered' })),
    );
    await check('signed-in user cannot delete a catalog program', () =>
      assertFails(deleteDoc(catalogDoc(alice))),
    );

    console.log('users/{uid}/running_progress');
    await check('owner can create own progress', () =>
      assertSucceeds(setDoc(progressDoc(alice, 'alice'), validProgress())),
    );
    await check('owner can read own progress', () =>
      assertSucceeds(getDoc(progressDoc(alice, 'alice'))),
    );
    await check('owner can list own progress', () =>
      assertSucceeds(
        getDocs(collection(alice, 'users/alice/running_progress')),
      ),
    );
    await check('owner can update completed sessions', () =>
      assertSucceeds(
        updateDoc(progressDoc(alice, 'alice'), {
          completedSessions: { w1d1: LATER },
          updatedAt: LATER,
        }),
      ),
    );
    await check('owner cannot change startedAt on update', () =>
      assertFails(
        setDoc(
          progressDoc(alice, 'alice'),
          validProgress('run_c25k', { startedAt: LATER, updatedAt: LATER }),
        ),
      ),
    );
    await check('owner cannot add unknown fields on update', () =>
      assertFails(
        setDoc(
          progressDoc(alice, 'alice'),
          validProgress('run_c25k', { extra: true, updatedAt: LATER }),
        ),
      ),
    );
    await check('owner cannot delete own progress', () =>
      assertFails(deleteDoc(progressDoc(alice, 'alice'))),
    );
    await check('progress programId must match its document id', () =>
      assertFails(
        setDoc(progressDoc(alice, 'alice', 'run_5k'), validProgress('run_c25k')),
      ),
    );
    await check('progress must include startedAt', () => {
      const data = validProgress();
      delete data.startedAt;
      return assertFails(setDoc(progressDoc(alice, 'alice', 'run_5k'), data));
    });
    await check('progress startedAt must be a timestamp', () =>
      assertFails(
        setDoc(
          progressDoc(alice, 'alice', 'run_5k'),
          validProgress('run_5k', { startedAt: '2026-01-01' }),
        ),
      ),
    );
    await check('progress updatedAt must be a timestamp', () =>
      assertFails(
        setDoc(
          progressDoc(alice, 'alice', 'run_5k'),
          validProgress('run_5k', { updatedAt: '2026-01-01' }),
        ),
      ),
    );
    await check('progress completedSessions must be a map', () =>
      assertFails(
        setDoc(
          progressDoc(alice, 'alice', 'run_5k'),
          validProgress('run_5k', { completedSessions: [] }),
        ),
      ),
    );
    await check('progress rejects more than 400 completed sessions', () => {
      const big = {};
      for (let i = 0; i < 401; i++) big[`w1d${i}`] = NOW;
      return assertFails(
        setDoc(
          progressDoc(alice, 'alice', 'run_5k'),
          validProgress('run_5k', { completedSessions: big }),
        ),
      );
    });
    await check('other users cannot read progress', () =>
      assertFails(getDoc(progressDoc(bob, 'alice'))),
    );
    await check('other users cannot list progress', () =>
      assertFails(
        getDocs(collection(bob, 'users/alice/running_progress')),
      ),
    );
    await check('other users cannot create progress for the owner', () =>
      assertFails(
        setDoc(progressDoc(bob, 'alice', 'run_10k'), validProgress('run_10k')),
      ),
    );
    await check('other users cannot update the owner progress', () =>
      assertFails(
        setDoc(
          progressDoc(bob, 'alice'),
          validProgress('run_c25k', { updatedAt: LATER }),
        ),
      ),
    );
    await check('other users cannot delete the owner progress', () =>
      assertFails(deleteDoc(progressDoc(bob, 'alice'))),
    );
    await check('each user can keep separate progress', () =>
      assertSucceeds(
        setDoc(progressDoc(bob, 'bob'), validProgress('run_c25k')),
      ),
    );
    await check('signed-out user cannot read or write progress', async () => {
      await assertFails(getDoc(progressDoc(anon, 'alice')));
      await assertFails(
        setDoc(progressDoc(anon, 'alice'), validProgress()),
      );
    });

    console.log('users/{uid}/running_active');
    await check('owner can create the active pointer', () =>
      assertSucceeds(setDoc(activeDoc(alice, 'alice'), validActive())),
    );
    await check('owner can read the active pointer', () =>
      assertSucceeds(getDoc(activeDoc(alice, 'alice'))),
    );
    await check('owner can switch the active pointer', () =>
      assertSucceeds(
        setDoc(activeDoc(alice, 'alice'), validActive('run_10k', { updatedAt: LATER })),
      ),
    );
    await check('owner can delete the active pointer', () =>
      assertSucceeds(deleteDoc(activeDoc(alice, 'alice'))),
    );
    await check('active pointer doc id must be current', () =>
      assertFails(
        setDoc(activeDoc(alice, 'alice', 'other'), validActive()),
      ),
    );
    await check('active pointer cannot be deleted under another doc id', () =>
      assertFails(deleteDoc(activeDoc(alice, 'alice', 'other'))),
    );
    await check('active pointer requires a non-empty programId', () =>
      assertFails(
        setDoc(activeDoc(alice, 'alice'), validActive('')),
      ),
    );
    await check('active pointer requires updatedAt timestamp', () =>
      assertFails(
        setDoc(activeDoc(alice, 'alice'), { programId: 'run_c25k' }),
      ),
    );
    await check('active pointer rejects unknown fields', () =>
      assertFails(
        setDoc(
          activeDoc(alice, 'alice'),
          validActive('run_c25k', { extra: true }),
        ),
      ),
    );
    await check('other users cannot read the active pointer', () =>
      assertFails(getDoc(activeDoc(bob, 'alice'))),
    );
    await check('other users cannot write the active pointer', () =>
      assertFails(setDoc(activeDoc(bob, 'alice'), validActive())),
    );
    await check('other users cannot delete the active pointer', async () => {
      await assertSucceeds(setDoc(activeDoc(alice, 'alice'), validActive()));
      await assertFails(deleteDoc(activeDoc(bob, 'alice')));
    });
    await check('signed-out user cannot write the active pointer', async () => {
      await assertFails(setDoc(activeDoc(anon, 'alice'), validActive()));
      await assertFails(deleteDoc(activeDoc(anon, 'alice')));
    });
  } finally {
    await env.cleanup();
  }

  console.log(`\nAll ${passed} rules checks passed.`);
}

main().catch((error) => {
  console.error(error && error.stack ? error.stack : error);
  process.exitCode = 1;
});
