import { buildPostgresPoolConfig } from './postgres-pool-config';

describe('buildPostgresPoolConfig', () => {
  it('passes the connection string untouched when no custom CA certificate is configured', () => {
    const url = 'postgresql://game:game@localhost:5440/app';
    expect(buildPostgresPoolConfig({ databaseUrl: url, databaseCaCert: undefined })).toEqual({
      connectionString: url,
    });
  });

  it('strips sslmode and configures strict TLS verification when a custom CA certificate is provided', () => {
    const result = buildPostgresPoolConfig({
      databaseUrl: 'postgres://avnadmin:secret@pg.aivencloud.com:12345/defaultdb?sslmode=require&application_name=api',
      databaseCaCert: '-----BEGIN CERTIFICATE-----\nTEST\n-----END CERTIFICATE-----',
    });

    expect(result.connectionString).toBe(
      'postgres://avnadmin:secret@pg.aivencloud.com:12345/defaultdb?application_name=api',
    );
    expect(result.ssl).toEqual({
      ca: '-----BEGIN CERTIFICATE-----\nTEST\n-----END CERTIFICATE-----',
      rejectUnauthorized: true,
    });
  });
});
