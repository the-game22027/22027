import type { NestExpressApplication } from '@nestjs/platform-express';
import type { AddressInfo } from 'node:net';
import { randomUUID } from 'node:crypto';
import { io, type Socket } from 'socket.io-client';
import request from 'supertest';
import { createApiTestApp } from '../support/test-app';

describe('profile setup required until a username is chosen (e2e)', () => {
  let app: NestExpressApplication;
  let url: string;
  const sockets: Socket[] = [];

  beforeAll(async () => {
    app = await createApiTestApp();
    await app.listen(0);
    url = `http://127.0.0.1:${String((app.getHttpServer().address() as AddressInfo).port)}`;
  });

  afterEach(() => sockets.splice(0).forEach((socket) => socket.close()));

  afterAll(() => app.close());

  const signInWithoutUsername = async (): Promise<string> => {
    const res = await request(app.getHttpServer())
      .post('/v1/_dev/auth/sign-in')
      .send({ subject: randomUUID(), withoutUsername: true })
      .expect(201);
    expect(res.body.user).toMatchObject({ username: null, needsProfileSetup: true });
    return res.body.accessToken as string;
  };

  it('refuses game and social routes with 403 PROFILE_SETUP_REQUIRED, but lets the player finish setup', async () => {
    const token = await signInWithoutUsername();
    const auth = ['Authorization', `Bearer ${token}`] as const;

    const refused = await request(app.getHttpServer())
      .get('/v1/me/friends')
      .set(...auth)
      .expect(403);
    expect(refused.body.code).toBe('PROFILE_SETUP_REQUIRED');
    await request(app.getHttpServer())
      .get('/v1/me')
      .set(...auth)
      .expect(200);
    await request(app.getHttpServer())
      .get('/v1/competitions')
      .set(...auth)
      .expect(200);

    const username = `setup_${randomUUID().slice(0, 8)}`;
    const done = await request(app.getHttpServer())
      .patch('/v1/me')
      .set(...auth)
      .send({ username })
      .expect(200);
    expect(done.body).toMatchObject({ username, needsProfileSetup: false });
    await request(app.getHttpServer())
      .get('/v1/me/friends')
      .set(...auth)
      .expect(200);
  });

  it('refuses the socket handshake until the username is chosen', async () => {
    const token = await signInWithoutUsername();
    const socket = io(`${url}/_dev/socket`, { auth: { token }, transports: ['websocket'], reconnection: false });
    sockets.push(socket);
    const error = await new Promise<Error & { data?: { code?: string } }>((resolve) =>
      socket.once('connect_error', resolve),
    );
    expect(error.data?.code).toBe('PROFILE_SETUP_REQUIRED');
  });
});
