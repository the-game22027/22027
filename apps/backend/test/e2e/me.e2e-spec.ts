import type { NestExpressApplication } from '@nestjs/platform-express';
import { randomBytes, randomUUID } from 'node:crypto';
import sharp from 'sharp';
import request from 'supertest';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createFixtureWorld } from '../support/football';
import { bearer, devSignIn, type SignedIn } from '../support/sign-in';
import { createApiTestApp } from '../support/test-app';

describe('/v1/me (e2e)', () => {
  let app: NestExpressApplication;

  beforeAll(async () => {
    app = await createApiTestApp();
  });

  afterAll(() => app.close());

  describe('access token guard', () => {
    it('rejects a request with no token', async () => {
      const res = await request(app.getHttpServer()).get('/v1/me').expect(401);
      expect(res.body).toMatchObject({ code: 'UNAUTHENTICATED', status: 401 });
    });

    it('rejects a token that is not a valid JWT', async () => {
      await request(app.getHttpServer()).get('/v1/me').set('Authorization', 'Bearer not-a-jwt').expect(401);
    });

    it('rejects a non-Bearer scheme', async () => {
      const session = await devSignIn(app);
      await request(app.getHttpServer()).get('/v1/me').set('Authorization', `Basic ${session.accessToken}`).expect(401);
    });

    it('leaves health checks public', async () => {
      await request(app.getHttpServer()).get('/health/live').expect(200);
    });
  });

  describe('account status (04 §7)', () => {
    it.each(['SUSPENDED', 'PENDING_DELETION', 'DELETED'] as const)(
      'answers 403 ACCOUNT_DISABLED for a %s account, and still lets it sign out',
      async (status) => {
        const session = await devSignIn(app);
        await app.get(PrismaService).user.update({ where: { id: session.userId }, data: { status } });

        const res = await request(app.getHttpServer())
          .get('/v1/me')
          .set(...bearer(session))
          .expect(403);
        expect(res.body).toMatchObject({ code: 'ACCOUNT_DISABLED', status: 403 });
        await request(app.getHttpServer())
          .post('/v1/auth/logout')
          .set(...bearer(session))
          .expect(204);
      },
    );
  });

  it('returns the signed-in user', async () => {
    const session = await devSignIn(app);
    const res = await request(app.getHttpServer())
      .get('/v1/me')
      .set(...bearer(session))
      .expect(200);
    expect(res.body).toMatchObject({ id: session.userId, locale: 'ar', identities: [{ provider: 'GOOGLE' }] });
  });

  describe('PATCH /v1/me', () => {
    const uniqueUsername = () => `fan_${randomBytes(6).toString('hex')}`;
    const patch = (session: SignedIn, body: object) =>
      request(app.getHttpServer())
        .patch('/v1/me')
        .set(...bearer(session))
        .send(body);

    it('changes only the fields it receives', async () => {
      const session = await devSignIn(app);
      const username = uniqueUsername();

      const res = await patch(session, { displayName: '  Mo   Salah ', username, locale: 'en' }).expect(200);
      expect(res.body).toMatchObject({ displayName: 'Mo Salah', username, locale: 'en' });

      const after = await patch(session, { locale: 'ar' }).expect(200);
      expect(after.body).toMatchObject({ displayName: 'Mo Salah', username, locale: 'ar' });
    });

    it('clears a provider avatar with null', async () => {
      const session = await devSignIn(app);
      await app.get(PrismaService).userProfile.update({
        where: { userId: session.userId },
        data: { avatarUrl: 'https://lh3.googleusercontent.com/a/example' },
      });
      const res = await patch(session, { avatarUrl: null }).expect(200);
      expect(res.body).toMatchObject({ avatarUrl: null });
    });

    it.each([null, ''])('never removes the username (%j): every player needs one (ADR-0031)', async (username) => {
      const session = await devSignIn(app);
      const res = await patch(session, { username }).expect(400);
      expect(res.body).toMatchObject({ code: 'USERNAME_INVALID' });
    });

    it('refuses a reserved name in any letter case (DEC-92)', async () => {
      const res = await patch(await devSignIn(app), { username: 'Support' }).expect(400);
      expect(res.body).toMatchObject({ code: 'USERNAME_RESERVED' });
    });

    it('allows one free fix after the first name, then one change per cooldown (DEC-92)', async () => {
      const session = await devSignIn(app); // starts with a placeholder name: the first pick
      await patch(session, { username: uniqueUsername() }).expect(200);
      const res = await patch(session, { username: uniqueUsername() }).expect(409);
      expect(res.body).toMatchObject({ code: 'USERNAME_CHANGE_TOO_SOON', nextChangeAt: expect.any(String) });
    });

    it('treats usernames as case-insensitive when checking they are free', async () => {
      const username = uniqueUsername();
      await patch(await devSignIn(app), { username }).expect(200);

      const res = await patch(await devSignIn(app), { username: username.toUpperCase() }).expect(409);
      expect(res.body).toMatchObject({ code: 'USERNAME_TAKEN' });
    });

    it('rejects a badly formed username', async () => {
      const res = await patch(await devSignIn(app), { username: 'no spaces!' }).expect(400);
      expect(res.body).toMatchObject({ code: 'USERNAME_INVALID' });
    });

    it('sets and clears the favourite team', async () => {
      const session = await devSignIn(app);
      const { home } = await createFixtureWorld(app.get(PrismaService));

      const set = await patch(session, { favouriteTeamId: home.id }).expect(200);
      expect(set.body).toMatchObject({ favouriteTeamId: home.id });

      const cleared = await patch(session, { favouriteTeamId: null }).expect(200);
      expect(cleared.body).toMatchObject({ favouriteTeamId: null });
    });

    it('answers 422 for a team that does not exist', async () => {
      const res = await patch(await devSignIn(app), { favouriteTeamId: randomUUID() }).expect(422);
      expect(res.body).toMatchObject({ code: 'TEAM_NOT_FOUND' });
    });

    it('rejects a blank display name', async () => {
      const res = await patch(await devSignIn(app), { displayName: '    ' }).expect(400);
      expect(res.body).toMatchObject({ code: 'DISPLAY_NAME_INVALID' });
    });

    it.each([
      { displayName: null },
      { locale: 'fr' },
      { avatarUrl: 'https://example.com/a.png' },
      { avatarUrl: 'http://not-https.example/a.png' },
      { avatarUrl: '' },
      { status: 'X' },
    ])('rejects %j at the edge', async (body) => {
      const res = await patch(await devSignIn(app), body).expect(400);
      expect(res.body).toMatchObject({ code: 'VALIDATION_FAILED' });
    });
  });

  describe('PUT & DELETE /v1/me/avatar', () => {
    const samplePng = () =>
      sharp({ create: { width: 320, height: 180, channels: 3, background: { r: 255, g: 178, b: 26 } } })
        .png()
        .toBuffer();

    it('uploads a photo, serves it as WebP, cleans up on replace, and removes on DELETE', async () => {
      const session = await devSignIn(app);
      const png = await samplePng();

      const first = await request(app.getHttpServer())
        .put('/v1/me/avatar')
        .set(...bearer(session))
        .attach('file', png, { filename: 'me.png', contentType: 'image/png' })
        .expect(200);
      const firstUrl: string = first.body.avatarUrl;
      expect(firstUrl).toMatch(/^http:\/\/localhost:3000\/media\/avatars\/.+\.webp$/);

      const firstPath = new URL(firstUrl).pathname;
      const served = await request(app.getHttpServer()).get(firstPath).expect(200);
      expect(served.headers['content-type']).toMatch(/image\/webp/);
      expect(served.headers['cache-control']).toMatch(/immutable/);

      const second = await request(app.getHttpServer())
        .put('/v1/me/avatar')
        .set(...bearer(session))
        .attach('file', png, { filename: 'me2.png', contentType: 'image/png' })
        .expect(200);
      const secondUrl: string = second.body.avatarUrl;
      expect(secondUrl).not.toBe(firstUrl);
      await request(app.getHttpServer()).get(firstPath).expect(404);

      const deleted = await request(app.getHttpServer())
        .delete('/v1/me/avatar')
        .set(...bearer(session))
        .expect(200);
      expect(deleted.body).toMatchObject({ avatarUrl: null });
      await request(app.getHttpServer()).get(new URL(secondUrl).pathname).expect(404);
    });

    it('rejects non-image and SVG uploads', async () => {
      const session = await devSignIn(app);
      const svg = Buffer.from('<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>');

      const svgRes = await request(app.getHttpServer())
        .put('/v1/me/avatar')
        .set(...bearer(session))
        .attach('file', svg, { filename: 'bad.svg', contentType: 'image/svg+xml' })
        .expect(400);
      expect(svgRes.body).toMatchObject({ code: 'AVATAR_IMAGE_INVALID' });

      const missingRes = await request(app.getHttpServer())
        .put('/v1/me/avatar')
        .set(...bearer(session))
        .expect(400);
      expect(missingRes.body).toMatchObject({ code: 'AVATAR_IMAGE_INVALID' });
    });

    it('refuses a file over the configured size while reading it', async () => {
      const session = await devSignIn(app);
      const tooBig = Buffer.alloc(5_242_880 + 1, 1);

      const res = await request(app.getHttpServer())
        .put('/v1/me/avatar')
        .set(...bearer(session))
        .attach('file', tooBig, { filename: 'big.png', contentType: 'image/png' })
        .expect(413);
      expect(res.body).toMatchObject({ code: 'PAYLOAD_TOO_LARGE' });
    });
  });

  it('DELETE /v1/me answers 202 and ends the sessions', async () => {
    const session = await devSignIn(app);
    await request(app.getHttpServer())
      .delete('/v1/me')
      .set(...bearer(session))
      .expect(202);
    await request(app.getHttpServer())
      .post('/v1/auth/refresh')
      .send({ refreshToken: session.refreshToken })
      .expect(401);
  });
});
