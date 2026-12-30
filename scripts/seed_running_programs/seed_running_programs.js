#!/usr/bin/env node
// Admin seed for the shared `running_programs` catalog.
//
// Safe to run more than once: every document is created with `create()` only
// after checking it does not already exist. Existing documents are never
// updated or deleted. The Firestore rules deny all client writes to
// `running_programs`, so this script must run with admin credentials.
//
// Usage:
//   npm --prefix scripts/seed_running_programs ci
//   $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\service-account.json"
//   node scripts/seed_running_programs/seed_running_programs.js --project resolve-3b70d
//
// Options:
//   --project <id>   Firebase project id (optional; defaults to the credentials)
//   --dry-run        Validate the seed file and print what would be created
//   --help           Show this help
//
// Never commit the service account key. Keep it outside the repository or in
// a path ignored by .gitignore. The script honours FIRESTORE_EMULATOR_HOST if
// you want to seed the local emulator instead of production.

'use strict';

const fs = require('fs');
const path = require('path');

const COLLECTION = 'running_programs';
const SEED_FILE = path.resolve(__dirname, '../../test_data/running_programs.json');

function parseArgs(argv) {
  const args = { projectId: null, dryRun: false, help: false };
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === '--dry-run') {
      args.dryRun = true;
    } else if (arg === '--help' || arg === '-h') {
      args.help = true;
    } else if (arg === '--project') {
      const value = argv[++i];
      if (!value) throw new Error('--project needs a project id.');
      args.projectId = value;
    } else {
      throw new Error(`Unknown argument: ${arg}`);
    }
  }
  return args;
}

function printHelp() {
  console.log(`Seed the running_programs Firestore catalog.

Usage:
  node seed_running_programs.js [--project <id>] [--dry-run]

Environment:
  GOOGLE_APPLICATION_CREDENTIALS  Path to a service account key JSON file
                                 (never commit this file).
  FIRESTORE_EMULATOR_HOST        Optional; target the local emulator instead.

The script only creates missing documents. Existing documents are skipped,
never updated or deleted, so it is safe to run more than once.`);
}

function readSeedFile() {
  if (!fs.existsSync(SEED_FILE)) {
    throw new Error(`Seed file not found: ${SEED_FILE}`);
  }
  const raw = fs.readFileSync(SEED_FILE, 'utf8');
  const parsed = JSON.parse(raw);
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
    throw new Error('Seed file must be an object keyed by program id.');
  }
  const programs = Object.entries(parsed);
  if (programs.length === 0) {
    throw new Error('Seed file has no programs.');
  }
  for (const [id, data] of programs) {
    validateProgram(id, data);
  }
  return programs;
}

function validateProgram(id, data) {
  if (typeof id !== 'string' || id.trim() === '') {
    throw new Error('Program id must be a non-empty string.');
  }
  if (!data || typeof data !== 'object') {
    throw new Error(`${id}: program data must be an object.`);
  }
  if (typeof data.title !== 'string' || data.title.trim() === '') {
    throw new Error(`${id}: title is required.`);
  }
  if (typeof data.weeks !== 'number' || !Array.isArray(data.schedule)) {
    throw new Error(`${id}: weeks and schedule are required.`);
  }
  if (data.schedule.length !== data.weeks) {
    throw new Error(`${id}: schedule has ${data.schedule.length} weeks, expected ${data.weeks}.`);
  }
  for (const week of data.schedule) {
    if (!Array.isArray(week.days) || week.days.length !== 7) {
      throw new Error(`${id}: week ${week.week} must have 7 days.`);
    }
  }
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (args.help) {
    printHelp();
    return;
  }

  const programs = readSeedFile();
  console.log(`Found ${programs.length} running programs in ${SEED_FILE}`);

  if (args.dryRun) {
    for (const [id] of programs) {
      console.log(`[dry-run] would create ${COLLECTION}/${id} if missing`);
    }
    console.log('Dry run complete. Nothing was written.');
    return;
  }

  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS && !process.env.FIRESTORE_EMULATOR_HOST) {
    throw new Error(
      'Set GOOGLE_APPLICATION_CREDENTIALS to a service account key path ' +
      '(or FIRESTORE_EMULATOR_HOST for the local emulator).',
    );
  }

  const admin = require('firebase-admin');
  admin.initializeApp({
    credential: admin.credential.applicationDefault(),
    ...(args.projectId ? { projectId: args.projectId } : {}),
  });

  const db = admin.firestore();
  const collection = db.collection(COLLECTION);

  let created = 0;
  let skipped = 0;
  for (const [id, data] of programs) {
    const ref = collection.doc(id);
    const existing = await ref.get();
    if (existing.exists) {
      skipped++;
      console.log(`skip   ${COLLECTION}/${id} (already exists, left untouched)`);
      continue;
    }
    try {
      await ref.create(data);
      created++;
      console.log(`create ${COLLECTION}/${id}`);
    } catch (error) {
      if (error && error.code === 6) {
        skipped++;
        console.log(`skip   ${COLLECTION}/${id} (created meanwhile, left untouched)`);
      } else {
        throw error;
      }
    }
  }

  console.log(`Done. Created ${created}, skipped ${skipped} existing.`);
  if (args.projectId) {
    console.log(`Project: ${args.projectId}`);
  }
}

main().catch((error) => {
  console.error(`Seed failed: ${error.message || error}`);
  process.exitCode = 1;
});
