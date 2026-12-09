import { spawn, spawnSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';

const CA_FILE = '/tmp/the-game-database-ca.pem';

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

function runMigrationsOrExit(): void {
  if (process.env['SKIP_STARTUP_MIGRATIONS'] === 'true') return;
  const result = spawnSync('./node_modules/.bin/prisma', ['migrate', 'deploy'], {
    stdio: 'inherit',
    env: buildMigrationEnv(),
  });
  if (result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

runMigrationsOrExit();

const server = spawn(process.execPath, ['dist/main.combined.js'], {
  stdio: 'inherit',
  env: process.env,
});

for (const signal of ['SIGTERM', 'SIGINT'] as const) {
  process.on(signal, () => {
    server.kill(signal);
  });
}

server.on('exit', (code, signal) => {
  if (signal) {
    process.kill(process.pid, signal);
    return;
  }
  process.exit(code ?? 0);
});
