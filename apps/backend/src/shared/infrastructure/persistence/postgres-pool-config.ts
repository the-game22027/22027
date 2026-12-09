import type { PoolConfig } from 'pg';
import type { AppConfig } from '../config';

/**
 * Builds the `pg` Pool configuration from `AppConfig`.
 *
 * When a managed database (such as Aiven) requires a custom CA certificate, `pg-connection-string`
 * parses `?sslmode=require` into `ssl: {}`, which silently discards any explicit `ssl.ca` option.
 * Removing `sslmode` from the URL lets Node verify the server strictly against the provided CA.
 */
export function buildPostgresPoolConfig(config: Pick<AppConfig, 'databaseUrl' | 'databaseCaCert'>): PoolConfig {
  if (!config.databaseCaCert) {
    return { connectionString: config.databaseUrl };
  }
  const url = new URL(config.databaseUrl);
  url.searchParams.delete('sslmode');
  return {
    connectionString: url.toString(),
    ssl: { ca: config.databaseCaCert, rejectUnauthorized: true },
  };
}
