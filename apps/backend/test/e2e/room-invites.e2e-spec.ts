import type { NestExpressApplication } from '@nestjs/platform-express';
import { randomUUID } from 'node:crypto';
import type { AddressInfo } from 'node:net';
import { io, type Socket } from 'socket.io-client';
import request from 'supertest';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { writeBattleConfigFile } from '../support/battle-config';
import { devSignIn } from '../support/sign-in';
import { createApiTestApp, testConfig } from '../support/test-app';

interface ServerEvent {
  type: string;
  roomId?: string;
  data: Record<string, unknown>;
}

interface InviteBody {
  inviteId: string;
  roomId: string;
  code: string;
  inviteUrl: string;
  inviter: { id: string };
  segments: { gameType: string; roundCount: number }[];
  memberCount: number;
  maxPlayers: number;
  expiresAt: string;
}

/** Rooms of at most 3, at most 4 ids per invite request, and invites that live `ttlMs`. */
function writeInviteBattleConfig(ttlMs: number): string {
  return writeBattleConfigFile((json) => {
    const config = json as { rooms: Record<string, unknown> };
    config.rooms = { ...config.rooms, maxPlayers: 3, invites: { ttlMs, maxPerRequest: 4 } };
  });
}

describe('room invites (e2e)', () => {
  let app: NestExpressApplication;
  let url: string;
  const sockets: Socket[] = [];

  const startApp = async (ttlMs: number) => {
    app = await createApiTestApp(testConfig({ BATTLE_CONFIG_PATH: writeInviteBattleConfig(ttlMs) }));
    await app.listen(0);
    url = `http://127.0.0.1:${String((app.getHttpServer().address() as AddressInfo).port)}`;
  };
  afterEach(() => sockets.splice(0).forEach((socket) => socket.close()));

  /** A signed-in player with a socket that records every server event, and REST helpers for rooms and friends. */
  const connectPlayer = async () => {
    const session = await devSignIn(app);
    const socket = io(`${url}/battles`, {
      auth: { token: session.accessToken },
      transports: ['websocket'],
      reconnection: false,
    });
    sockets.push(socket);
    const events: ServerEvent[] = [];
    socket.onAny((_name: string, payload: ServerEvent) => events.push(payload));
    await new Promise<void>((resolve) => socket.once('connect', resolve));
    const http = () => request(app.getHttpServer());
    const auth = (test: request.Test) => test.set('Authorization', `Bearer ${session.accessToken}`);
    const waitFor = async (type: string, match: (event: ServerEvent) => boolean = () => true, ms = 5_000) => {
      const deadline = Date.now() + ms;
      for (;;) {
        const found = events.find((event) => event.type === type && match(event));
        if (found) return found;
        if (Date.now() > deadline) throw new Error(`no ${type}; got ${events.map((ev) => ev.type).join(', ')}`);
        await new Promise((resolve) => setTimeout(resolve, 10));
      }
    };
    return {
      userId: session.userId,
      events,
      waitFor,
      create: () => auth(http().post('/v1/battle-rooms')).send({ gameType: 'VAULT' }),
      join: (code: string) => auth(http().post('/v1/battle-rooms/join')).send({ code }),
      close: (roomId: string) => auth(http().delete(`/v1/battle-rooms/${roomId}`)),
      invite: (roomId: string, userIds: string[]) =>
        auth(http().post(`/v1/battle-rooms/${roomId}/invites`)).send({ userIds }),
      waitingInvites: async () =>
        ((await auth(http().get('/v1/me/room-invites')).expect(200)).body as { items: InviteBody[] }).items,
      decline: (inviteId: string) => auth(http().delete(`/v1/me/room-invites/${inviteId}`)),
      block: (userId: string) => auth(http().put(`/v1/me/blocks/${userId}`)),
      askFriend: (userId: string) => auth(http().post('/v1/friend-requests')).send({ userId }),
      acceptFriend: (requestId: string) => auth(http().post(`/v1/friend-requests/${requestId}/accept`)),
    };
  };
  type Player = Awaited<ReturnType<typeof connectPlayer>>;

  const makeFriends = async (a: Player, b: Player) => {
    const sent = await a.askFriend(b.userId).expect(201);
    await b.acceptFriend((sent.body as { id: string }).id).expect(200);
  };
  const createRoom = async (host: Player) =>
    (await host.create().expect(201)).body as { id: string; code: string; members: unknown[] };
  const resultsOf = (res: request.Response) =>
    Object.fromEntries(
      (res.body as { results: { userId: string; result: string }[] }).results.map((r) => [r.userId, r.result]),
    );

  describe('with invites that live a minute', () => {
    beforeAll(() => startApp(60_000));
    afterAll(() => app.close());

    it('invites a friend once, delivers it on the socket and the list, and the join accepts it', async () => {
      const [host, friend, member, stranger] = [
        await connectPlayer(),
        await connectPlayer(),
        await connectPlayer(),
        await connectPlayer(),
      ];
      await makeFriends(host, friend);
      const room = await createRoom(host);
      await member.join(room.code).expect(200);

      const sent = await host.invite(room.id, [friend.userId, stranger.userId, host.userId, member.userId]).expect(200);
      expect(resultsOf(sent)).toEqual({
        [friend.userId]: 'INVITED',
        [stranger.userId]: 'NOT_AVAILABLE',
        [host.userId]: 'NOT_AVAILABLE',
        [member.userId]: 'ALREADY_MEMBER',
      });
      const delivered = await friend.waitFor('room:invite', (event) => event.roomId === room.id);
      const invite = delivered.data['invite'] as InviteBody;
      expect(invite).toMatchObject({ roomId: room.id, code: room.code, inviter: { id: host.userId }, memberCount: 2 });
      expect(invite.maxPlayers).toBe(3);
      expect(invite.inviteUrl).toBe(`https://the-game22027.github.io/r/${room.code}`);
      expect(invite.segments[0]?.gameType).toBe('VAULT');
      expect(stranger.events.some((event) => event.type === 'room:invite')).toBe(false);

      const event = await app.get(PrismaService).outboxEvent.findFirst({
        where: { type: 'RoomInviteSent', aggregateId: invite.inviteId },
      });
      expect(event?.payload).toMatchObject({ roomId: room.id, inviterId: host.userId, inviteeId: friend.userId });

      expect(resultsOf(await host.invite(room.id, [friend.userId]).expect(200))).toEqual({
        [friend.userId]: 'ALREADY_INVITED',
      });
      expect(friend.events.filter((ev) => ev.type === 'room:invite')).toHaveLength(1);
      expect((await friend.waitingInvites()).map((item) => item.inviteId)).toEqual([invite.inviteId]);

      await friend.join(invite.code).expect(200);
      expect(await friend.waitingInvites()).toEqual([]);
    });

    it('lets the invitee decline silently, and a new invite can follow', async () => {
      const [host, friend] = [await connectPlayer(), await connectPlayer()];
      await makeFriends(host, friend);
      const room = await createRoom(host);
      await host.invite(room.id, [friend.userId]).expect(200);
      const [invite] = await friend.waitingInvites();

      await friend.decline(invite.inviteId).expect(204);
      await friend.decline(invite.inviteId).expect(204);
      await host.decline(invite.inviteId).expect(204);
      await friend.decline(randomUUID()).expect(204);
      expect(await friend.waitingInvites()).toEqual([]);
      expect(host.events.some((event) => event.type.startsWith('room:invite'))).toBe(false);

      expect(resultsOf(await host.invite(room.id, [friend.userId]).expect(200))).toEqual({
        [friend.userId]: 'INVITED',
      });
    });

    it('hides a friend who blocked another member, and ends invites when the room closes', async () => {
      const [host, friend, member, blocker] = [
        await connectPlayer(),
        await connectPlayer(),
        await connectPlayer(),
        await connectPlayer(),
      ];
      await makeFriends(host, friend);
      await makeFriends(host, blocker);
      const room = await createRoom(host);
      await member.join(room.code).expect(200);
      await blocker.block(member.userId).expect(204);

      expect(resultsOf(await host.invite(room.id, [friend.userId, blocker.userId]).expect(200))).toEqual({
        [friend.userId]: 'INVITED',
        [blocker.userId]: 'NOT_AVAILABLE',
      });
      const delivered = await friend.waitFor('room:invite', (event) => event.roomId === room.id);
      const inviteId = (delivered.data['invite'] as InviteBody).inviteId;

      await host.close(room.id).expect(204);
      const cancelled = await friend.waitFor('room:invite-cancelled', (event) => event.roomId === room.id);
      expect(cancelled.data).toEqual({ inviteId });
      expect(await friend.waitingInvites()).toEqual([]);
    });

    it('refuses a non-member, a full room and too many ids', async () => {
      const [host, friend, other, third] = [
        await connectPlayer(),
        await connectPlayer(),
        await connectPlayer(),
        await connectPlayer(),
      ];
      const room = await createRoom(host);
      await other
        .invite(room.id, [friend.userId])
        .expect(404)
        .expect((res) => expect(res.body.code).toBe('ROOM_NOT_FOUND'));
      await host
        .invite(
          room.id,
          [1, 2, 3, 4, 5].map(() => randomUUID()),
        )
        .expect(400)
        .expect((res) => expect(res.body.code).toBe('TOO_MANY_INVITEES'));

      await other.join(room.code).expect(200);
      await third.join(room.code).expect(200);
      await host
        .invite(room.id, [friend.userId])
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('ROOM_FULL'));
    });
  });

  describe('with invites that live half a second', () => {
    beforeAll(() => startApp(500));
    afterAll(() => app.close());

    it('drops an expired invite from the list, and the same friend can be invited again', async () => {
      const [host, friend] = [await connectPlayer(), await connectPlayer()];
      await makeFriends(host, friend);
      const room = await createRoom(host);
      await host.invite(room.id, [friend.userId]).expect(200);
      expect(await friend.waitingInvites()).toHaveLength(1);

      await new Promise((resolve) => setTimeout(resolve, 700));
      expect(await friend.waitingInvites()).toEqual([]);
      expect(resultsOf(await host.invite(room.id, [friend.userId]).expect(200))).toEqual({
        [friend.userId]: 'INVITED',
      });
    });
  });
});
