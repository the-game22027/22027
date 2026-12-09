import { buildBullConnectionOptions, buildRedisClientOptions } from './redis-connection-options';

describe('redis connection options', () => {
  it('omits custom TLS config when no CA certificate is provided', () => {
    const config = { redisUrl: 'redis://localhost:6379', redisCaCert: undefined };
    expect(buildRedisClientOptions(config)).toEqual({
      enableOfflineQueue: false,
      maxRetriesPerRequest: 1,
    });
    expect(buildBullConnectionOptions(config)).toEqual({
      url: 'redis://localhost:6379',
    });
  });

  it('attaches verified TLS CA options to both ioredis and BullMQ when REDIS_CA_CERT is set', () => {
    const ca = '-----BEGIN CERTIFICATE-----\nVALKEY\n-----END CERTIFICATE-----';
    const config = { redisUrl: 'rediss://default:secret@valkey.aivencloud.com:12345', redisCaCert: ca };

    expect(buildRedisClientOptions(config)).toEqual({
      enableOfflineQueue: false,
      maxRetriesPerRequest: 1,
      tls: { ca, rejectUnauthorized: true },
    });
    expect(buildBullConnectionOptions(config)).toEqual({
      url: 'rediss://default:secret@valkey.aivencloud.com:12345',
      tls: { ca, rejectUnauthorized: true },
    });
  });
});
