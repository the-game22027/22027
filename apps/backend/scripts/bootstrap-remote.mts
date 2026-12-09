import { spawnSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';

/**
 * One-shot bootstrap for a freshly provisioned remote database (e.g. Aiven Free Postgres):
 *   1. Applies all Prisma migrations
 *   2. Activates the dev battle scoring rule set (idempotent)
 *   3. Imports and publishes the latest question bank bundle (dev-0025, idempotent)
 *   4. Optionally seeds the showcase account when SHOWCASE_PASSWORD is set
 *
 * Usage (from apps/backend):
 *   DATABASE_URL="..." DATABASE_CA_CERT="..." REDIS_URL="..." REDIS_CA_CERT="..." \
 *   JWT_PRIVATE_KEY="..." JWT_KEY_ID="..." npm run bootstrap:remote
 */
const BUNDLE_VERSION = process.env['BOOTSTRAP_BUNDLE_VERSION'] ?? 'dev-0025';
const CA_FILE = '/tmp/the-game-remote-ca.pem';

function buildMigrationEnv(): NodeJS.ProcessEnv {
  const env: NodeJS.ProcessEnv = { ...process.env };
  const rawCa = env['DATABASE_CA_CERT']?.trim();
  const databaseUrl = env['DATABASE_URL'];
  if (!rawCa || !databaseUrl) return env;

  writeFileSync(CA_FILE, `${rawCa.replaceAll('\\n', '\n')}\n`, { mode: 0o600 });
  const url = new URL(databaseUrl);
  url.searchParams.set('sslrootcert', CA_FILE);
  if (!url.searchParams.has('sslmode')) {
    url.searchParams.set('sslmode', 'verify-ca');
  }
  env['DATABASE_URL'] = url.toString();
  return env;
}

function runStep(label: string, command: string, args: string[], env: NodeJS.ProcessEnv = process.env): void {
  console.log(`\n==> ${label}`);
  const result = spawnSync(command, args, { stdio: 'inherit', env });
  if (result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

runStep('Applying Prisma migrations', 'npx', ['prisma', 'migrate', 'deploy'], buildMigrationEnv());
runStep('Activating battle scoring rule set', 'npm', [
  'run',
  'cli',
  '--',
  'battles:activate-rule-set',
  'config/scoring/battle.dev.json',
]);
runStep(`Importing question bundle ${BUNDLE_VERSION}`, 'npm', [
  'run',
  'cli',
  '--',
  'questions:import',
  `../../data/bundles/${BUNDLE_VERSION}`,
]);
runStep(`Publishing question bundle ${BUNDLE_VERSION}`, 'npm', [
  'run',
  'cli',
  '--',
  'questions:publish',
  BUNDLE_VERSION,
  '--include-drafts',
]);

const showcasePassword = process.env['SHOWCASE_PASSWORD']?.trim();
if (showcasePassword) {
  runStep('Seeding showcase account', 'npm', ['run', 'cli', '--', 'dev:seed-showcase', '--password', showcasePassword]);
}

console.log('\nRemote database bootstrap completed cleanly.');
