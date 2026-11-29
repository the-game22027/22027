import type { NestExpressApplication } from '@nestjs/platform-express';
import request from 'supertest';
import { createApiTestApp, testConfig } from '../support/test-app';

let counter = 0;
const newName = (): string => `fan_${Date.now().toString(36)}${counter++}`;

describe('username + password sign-in (e2e)', () => {
  let app: NestExpressApplication;
  const http = (): ReturnType<typeof request> => request(app.getHttpServer());

  beforeAll(async () => {
    app = await createApiTestApp(
      testConfig({
        LOGIN_MAX_FAILED_ATTEMPTS_PER_IP: '3',
        LOGIN_MAX_FAILED_ATTEMPTS: '6',
        LOGIN_MAX_FAILED_ATTEMPTS_PER_DEVICE: '2',
        RATE_LIMIT_AUTH_PER_MINUTE: '1000',
        TRUST_PROXY_HOPS: '1',
      }),
    );
  });

  afterAll(async () => {
    await app.close();
  });

  it('registers (201), then logs in (200) with the same name in any letter case', async () => {
    const username = newName();
    const created = await http().post('/v1/auth/register').send({ username, password: 'correct horse' }).expect(201);
    expect(created.body).toMatchObject({
      isNewUser: true,
      user: { username, displayName: username, needsProfileSetup: false },
    });

    const loggedIn = await http()
      .post('/v1/auth/login')
      .send({ username: username.toUpperCase(), password: 'correct horse' })
      .expect(200);
    expect(loggedIn.body).toMatchObject({ isNewUser: false, user: { id: created.body.user.id } });
  });

  it('refuses a taken name (409), a bad name and a short password (400)', async () => {
    const username = newName();
    await http().post('/v1/auth/register').send({ username, password: 'correct horse' }).expect(201);
    const taken = await http()
      .post('/v1/auth/register')
      .send({ username: username.toUpperCase(), password: 'another one' })
      .expect(409);
    expect(taken.body.code).toBe('USERNAME_TAKEN');
    const badName = await http()
      .post('/v1/auth/register')
      .send({ username: 'a b', password: 'correct horse' })
      .expect(400);
    expect(badName.body.code).toBe('USERNAME_INVALID');
    const short = await http().post('/v1/auth/register').send({ username: newName(), password: 'short' }).expect(400);
    expect(short.body.code).toBe('PASSWORD_INVALID');
  });

  it('answers a wrong password and an unknown name the same way', async () => {
    const username = newName();
    await http().post('/v1/auth/register').send({ username, password: 'correct horse' }).expect(201);
    const wrongPassword = await http().post('/v1/auth/login').send({ username, password: 'nope nope' }).expect(401);
    const unknownName = await http()
      .post('/v1/auth/login')
      .send({ username: newName(), password: 'nope nope' })
      .expect(401);
    expect(wrongPassword.body.code).toBe('INVALID_CREDENTIALS');
    expect(unknownName.body.code).toBe('INVALID_CREDENTIALS');
    expect(unknownName.body.detail).toBe(wrongPassword.body.detail);
  });

  const login = (username: string, password: string, from: string, knownDeviceToken?: string) =>
    http()
      .post('/v1/auth/login')
      .set('X-Forwarded-For', from)
      .send({ username, password, ...(knownDeviceToken ? { knownDeviceToken } : {}) });

  it("a stranger's wrong guesses stop their device only; the owner's known device still signs in", async () => {
    const username = newName();
    const created = await http().post('/v1/auth/register').send({ username, password: 'correct horse' }).expect(201);
    const ownerDevice = created.body.knownDeviceToken as string;
    expect(ownerDevice).toEqual(expect.any(String));

    for (let attempt = 0; attempt < 3; attempt++) await login(username, 'wrong wrong', '203.0.113.1').expect(401);
    const stranger = await login(username, 'correct horse', '203.0.113.1').expect(429);
    expect(stranger.body.code).toBe('TOO_MANY_ATTEMPTS');

    const owner = await login(username, 'correct horse', '203.0.113.1', ownerDevice).expect(200);
    expect(owner.body.knownDeviceToken).toBeUndefined(); // the device keeps the token it has
    await login(username, 'correct horse', '198.51.100.7').expect(200); // another IP is not affected
  });

  it('waits all unknown devices together after the account limit, but not the known one', async () => {
    const username = newName();
    const created = await http().post('/v1/auth/register').send({ username, password: 'correct horse' }).expect(201);
    for (const ip of ['203.0.113.10', '203.0.113.11', '203.0.113.12']) {
      for (let attempt = 0; attempt < 2; attempt++) await login(username, 'wrong wrong', ip).expect(401);
    }
    await login(username, 'correct horse', '203.0.113.99').expect(429);
    await login(username, 'correct horse', '203.0.113.99', created.body.knownDeviceToken as string).expect(200);
  });

  it('forgets a known device after its own wrong passwords, and it starts over as an unknown one', async () => {
    const username = newName();
    const created = await http().post('/v1/auth/register').send({ username, password: 'correct horse' }).expect(201);
    const token = created.body.knownDeviceToken as string;
    for (let attempt = 0; attempt < 2; attempt++)
      await login(username, 'wrong wrong', '203.0.113.20', token).expect(401);

    const again = await login(username, 'correct horse', '203.0.113.20', token).expect(200);
    expect(again.body.knownDeviceToken).toEqual(expect.any(String));
    expect(again.body.knownDeviceToken).not.toBe(token);
  });

  it('changes the password, ends the old sessions and keeps the caller signed in', async () => {
    const username = newName();
    const first = await http().post('/v1/auth/register').send({ username, password: 'correct horse' }).expect(201);
    const other = await http().post('/v1/auth/login').send({ username, password: 'correct horse' }).expect(200);

    await http()
      .post('/v1/me/password')
      .set('Authorization', `Bearer ${first.body.accessToken}`)
      .send({ currentPassword: 'wrong wrong', newPassword: 'a brand new one' })
      .expect(403)
      .expect(({ body }) => expect(body.code).toBe('CURRENT_PASSWORD_WRONG'));
    const changed = await http()
      .post('/v1/me/password')
      .set('Authorization', `Bearer ${first.body.accessToken}`)
      .send({ currentPassword: 'correct horse', newPassword: 'a brand new one' })
      .expect(200);

    await http().post('/v1/auth/refresh').send({ refreshToken: other.body.refreshToken }).expect(401);
    await http().post('/v1/auth/refresh').send({ refreshToken: changed.body.refreshToken }).expect(200);
    await http().post('/v1/auth/login').send({ username, password: 'correct horse' }).expect(401);
    const after = await login(
      username,
      'a brand new one',
      '203.0.113.30',
      first.body.knownDeviceToken as string,
    ).expect(200);
    expect(after.body.knownDeviceToken).toEqual(expect.any(String)); // the old token was forgotten
    expect(changed.body.knownDeviceToken).toEqual(expect.any(String));
  });

  it('answers 409 PASSWORD_NOT_SET for an account that signs in only with a social provider', async () => {
    const social = await http().post('/v1/_dev/auth/sign-in').send({ subject: newName() }).expect(201);
    const res = await http()
      .post('/v1/me/password')
      .set('Authorization', `Bearer ${social.body.accessToken}`)
      .send({ currentPassword: 'anything at all', newPassword: 'a brand new one' })
      .expect(409);
    expect(res.body.code).toBe('PASSWORD_NOT_SET');
  });
});
