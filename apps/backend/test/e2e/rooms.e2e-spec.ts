import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import type { AddressInfo } from 'node:net';
import { io, type Socket } from 'socket.io-client';
import request from 'supertest';
import { ImportQuestionBundle } from '../../src/modules/question-bank/application/import-question-bundle';
import { QuestionBankFacade } from '../../src/modules/question-bank/application/question-bank.facade';
import { QuestionBankCliModule } from '../../src/modules/question-bank/question-bank-cli.module';
import { CoreModule } from '../../src/shared/infrastructure/core.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { writeBattleConfigFile } from '../support/battle-config';
import { bundle, exclusiveFixture, imposterFixture, vaultLine, withTopics } from '../support/question-bundles';
import { devSignIn } from '../support/sign-in';
import { createApiTestApp, testConfig } from '../support/test-app';

interface ServerEvent {
  type: string;
  roomId?: string;
  battleId?: string;
  version?: number;
  data: Record<string, unknown>;
}

interface RoomBody {
  id: string;
  code: string;
  inviteUrl: string;
  status: string;
  host: { id: string };
  members: { user: { id: string } }[];
  maxPlayers: number;
  gameType: string;
  difficultyLevel: string;
  topics: string[];
  currentBattleId: string | null;
}

/** Rooms of at most 3 (or `maxPlayers`), a fast single-round VAULT and IMPOSTER, and an idle timeout this test chooses. */
function writeRoomBattleConfig(idleMs: number, maxPlayers = 3): string {
  return writeBattleConfigFile((json) => {
    const config = json as {
      engine: Record<string, number>;
      rooms: Record<string, unknown>;
      gameTypes: Record<string, Record<string, unknown>>;
    };
    config.engine = {
      readyTimeoutMs: 2_000,
      latencyGraceMs: 50,
      betweenRoundsMs: 50,
      betweenSegmentsMs: 50,
      reconnectGraceMs: 500,
    };
    config.rooms = { ...config.rooms, maxPlayers, idleMs };
    Object.assign(config.gameTypes['VAULT'] ?? {}, { roundCount: 1, targetScore: 1, roundMs: 5_000 });
    Object.assign(config.gameTypes['IMPOSTER'] ?? {}, {
      roundCount: 1,
      clueRounds: 1,
      clueMs: 5_000,
      voteMs: 2_500,
      guessMs: 5_000,
    });
    Object.assign(config.gameTypes['EXCLUSIVE'] ?? {}, {
      roundCount: 3,
      pickMs: 3_000,
      writeMs: 8_000,
      revealStepMs: 20,
      revealHoldMs: 50,
    });
  });
}

describe('private rooms (e2e)', () => {
  let app: NestExpressApplication;
  let url: string;
  const sockets: Socket[] = [];

  const imposter = imposterFixture();
  const exclusive = exclusiveFixture();
  // Two more vaults (same code) tagged with a topic of this run; five more topics listed with no rounds (08 §8.1).
  const topic = `topic-${randomUUID().slice(0, 8)}`;
  const emptyTopics = [1, 2, 3, 4, 5].map((n) => `${topic}-empty-${String(n)}`);
  const taggedVaultKeys = [`test:${randomUUID()}`, `test:${randomUUID()}`];
  let taggedVaultIds: string[] = [];

  /** Four published vaults (answers [11, 6, 23, 3]), enough for a battle and its rematch with nobody seeing one twice; two secrets. */
  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(testConfig()), QuestionBankCliModule],
    }).compile();
    await moduleRef.init();
    const version = `rooms-e2e-${randomUUID()}`;
    await moduleRef
      .get(ImportQuestionBundle)
      .importBundle(
        withTopics(
          bundle(
            version,
            [
              ...[1, 2, 3, 4].map(() => vaultLine(`test:${randomUUID()}`)),
              ...taggedVaultKeys.map((key) => ({ ...vaultLine(key), topics: [topic] })),
              imposter.line(`test:${randomUUID()}`),
              imposter.line(`test:${randomUUID()}`),
              ...[1, 2, 3].map(() => exclusive.line(`test:${randomUUID()}`)),
            ],
            [...imposter.entities, ...exclusive.entities],
          ),
          [topic, ...emptyTopics],
        ),
      );
    await moduleRef.get(QuestionBankFacade).publishQuestionsOfBundle(version);
    const tagged = await moduleRef
      .get(PrismaService)
      .question.findMany({ where: { externalKey: { in: taggedVaultKeys } }, select: { id: true } });
    taggedVaultIds = tagged.map((row) => row.id);
    await moduleRef.close();
  });

  const startApp = async (idleMs: number, maxPlayers = 3) => {
    app = await createApiTestApp(testConfig({ BATTLE_CONFIG_PATH: writeRoomBattleConfig(idleMs, maxPlayers) }));
    await app.listen(0);
    url = `http://127.0.0.1:${String((app.getHttpServer().address() as AddressInfo).port)}`;
  };
  afterEach(() => sockets.splice(0).forEach((socket) => socket.close()));

  /** A signed-in player with a socket that records every server event, and REST helpers for rooms. */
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
    const waitFor = async (type: string, match: (event: ServerEvent) => boolean = () => true, ms = 8_000) => {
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
      send: (event: string, payload: Record<string, unknown>) =>
        socket.emitWithAck(event, { clientMsgId: randomUUID(), ...payload }) as Promise<{
          accepted: boolean;
          code?: string;
          data?: Record<string, unknown>;
        }>,
      create: (gameType = 'VAULT') => auth(http().post('/v1/battle-rooms')).send({ gameType }),
      join: (code: string) => auth(http().post('/v1/battle-rooms/join')).send({ code }),
      get: (roomId: string) => auth(http().get(`/v1/battle-rooms/${roomId}`)),
      update: (roomId: string, body: object) => auth(http().patch(`/v1/battle-rooms/${roomId}`)).send(body),
      start: (roomId: string) => auth(http().post(`/v1/battle-rooms/${roomId}/start`)),
      leave: (roomId: string, userId: string) => auth(http().delete(`/v1/battle-rooms/${roomId}/members/${userId}`)),
      close: (roomId: string) => auth(http().delete(`/v1/battle-rooms/${roomId}`)),
      playState: () => auth(http().get('/v1/me/play-state')),
      block: (userId: string) => auth(http().put(`/v1/me/blocks/${userId}`)),
      queue: (gameType = 'VAULT') => auth(http().post('/v1/battles/matchmaking')).send({ gameType }),
      topics: (gameType: string) => auth(http().get('/v1/battle-topics').query({ gameType })),
    };
  };
  type Player = Awaited<ReturnType<typeof connectPlayer>>;

  /** A host's room with these players joined. */
  const roomWith = async (host: Player, ...others: Player[]) => {
    const created = await host.create().expect(201);
    const room = created.body as RoomBody;
    for (const other of others) await other.join(room.code).expect(200);
    return room;
  };

  describe('with a long idle timeout', () => {
    beforeAll(() => startApp(60_000));
    afterAll(() => app.close());

    it('creates a room with a code, lets a friend in with it (any case), and tells the host', async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const room = (await host.create().expect(201)).body as RoomBody;
      expect(room).toMatchObject({ status: 'LOBBY', maxPlayers: 3, gameType: 'VAULT', difficultyLevel: 'MIXED' });
      expect(room.code).toMatch(/^[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{6}$/);
      expect(room.inviteUrl).toBe(`https://the-game22027.github.io/r/${room.code}`);
      expect(room.host.id).toBe(host.userId);

      const joined = (await friend.join(` ${room.code.toLowerCase()} `).expect(200)).body as RoomBody;
      expect(joined.members.map((member) => member.user.id)).toEqual([host.userId, friend.userId]);
      expect(await friend.join(room.code).expect(200)).toBeTruthy();
      const update = await host.waitFor('room:updated', (event) => event.roomId === room.id);
      expect((update.data['room'] as RoomBody).members).toHaveLength(2);
      expect(update.version).toBeGreaterThan(0);
      expect(((await friend.playState().expect(200)).body as { room: RoomBody }).room.id).toBe(room.id);
      const resync = await friend.send('room:resync', { roomId: room.id });
      expect(resync).toMatchObject({ accepted: true, data: { room: { id: room.id } } });
    });

    it('refuses a wrong code, a second activity, a blocked player, a non-host start and a duel with 3', async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const stranger = await connectPlayer();
      await friend
        .join('ZZZZZZ')
        .expect(404)
        .expect((res) => expect(res.body.code).toBe('ROOM_NOT_FOUND'));
      const room = await roomWith(host, friend);
      await friend
        .create()
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('PLAYER_BUSY'));
      await friend.queue().expect(409);
      await host.block(stranger.userId).expect(204);
      await stranger
        .join(room.code)
        .expect(404)
        .expect((res) => expect(res.body.code).toBe('ROOM_NOT_FOUND'));
      await friend
        .start(room.id)
        .expect(403)
        .expect((res) => expect(res.body.code).toBe('ROOM_NOT_HOST'));
      await stranger.get(room.id).expect(404);

      const third = await connectPlayer();
      await third.join(room.code).expect(200);
      await host.update(room.id, { gameType: 'GRID' }).expect(200);
      await host
        .start(room.id)
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('GAME_TYPE_PLAYER_COUNT'));
      await friend.update(room.id, { difficultyLevel: 'HARD' }).expect(403);
      const updated = (await host.update(room.id, { gameType: 'VAULT', difficultyLevel: 'EASY' }).expect(200))
        .body as RoomBody;
      expect(updated).toMatchObject({ gameType: 'VAULT', difficultyLevel: 'EASY' });
    });

    it('plays a 3-player VAULT battle, goes back to the lobby, and plays a rematch', async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const third = await connectPlayer();
      const room = await roomWith(host, friend, third);

      for (const round of [1, 2]) {
        const battleId = ((await host.start(room.id).expect(202)).body as { battleId: string }).battleId;
        for (const player of [host, friend, third]) {
          const found = await player.waitFor('battle:found', (event) => event.battleId === battleId);
          expect(found.data).toMatchObject({ mode: 'ROOM', roomId: room.id });
          expect(found.data['players']).toHaveLength(3);
          await player.send('battle:ready', { battleId });
        }
        await friend.waitFor('round:start', (event) => event.battleId === battleId);
        expect(await friend.send('vault:try', { battleId, roundNo: 1, answers: [11, 6, 23, 3] })).toMatchObject({
          accepted: true,
        });
        const completed = await friend.waitFor('battle:completed', (event) => event.battleId === battleId);
        expect(completed.data).toMatchObject({ endReason: 'COMPLETED', you: { outcome: 'WIN' }, pointsPending: false });
        // Back in the lobby: the next start is a rematch.
        await host.waitFor(
          'room:updated',
          (event) => (event.data['room'] as RoomBody).status === 'LOBBY' && event.version !== undefined && round > 0,
        );
        const lobby = (await host.get(room.id).expect(200)).body as RoomBody;
        expect(lobby).toMatchObject({ status: 'LOBBY', currentBattleId: null });
        expect(lobby.members).toHaveLength(3);
        host.events.splice(0);
      }
    });

    it("plays the host's list of games in order, refusing a list past the limits (08 §19.4)", async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const room = await roomWith(host, friend);
      await host
        .update(room.id, { segments: Array.from({ length: 6 }, () => ({ gameType: 'VAULT' })) })
        .expect(400)
        .expect((res) => expect(res.body.code).toBe('INVALID_SEGMENTS'));
      await host
        .update(room.id, { segments: [{ gameType: 'VAULT', roundCount: 3 }] })
        .expect(400)
        .expect((res) => expect(res.body.code).toBe('INVALID_SEGMENTS'));
      const updated = (
        await host
          .update(room.id, {
            segments: [{ gameType: 'VAULT' }, { gameType: 'VAULT', roundCount: 1 }],
          })
          .expect(200)
      ).body as RoomBody & { segments: { gameType: string; roundCount: number }[] };
      expect(updated.segments).toEqual([
        { gameType: 'VAULT', roundCount: 1 },
        { gameType: 'VAULT', roundCount: 1 },
      ]);

      const battleId = ((await host.start(room.id).expect(202)).body as { battleId: string }).battleId;
      for (const player of [host, friend]) {
        const found = await player.waitFor('battle:found', (event) => event.battleId === battleId);
        expect(found.data['segments']).toEqual([
          { segmentNo: 1, gameType: 'VAULT', roundCount: 1 },
          { segmentNo: 2, gameType: 'VAULT', roundCount: 1 },
        ]);
        await player.send('battle:ready', { battleId });
      }
      for (const roundNo of [1, 2]) {
        await friend.waitFor(
          'round:start',
          (event) => event.battleId === battleId && event.data['roundNo'] === roundNo,
        );
        expect(await friend.send('vault:try', { battleId, roundNo, answers: [11, 6, 23, 3] })).toMatchObject({
          accepted: true,
        });
      }
      const completed = await friend.waitFor('battle:completed', (event) => event.battleId === battleId);
      expect(completed.data).toMatchObject({ you: { placement: 1, outcome: 'WIN', score: 2 } });
      // The same game twice never plays the same question twice.
      const questionIds = friend.events
        .filter((event) => event.type === 'round:result' && event.battleId === battleId)
        .map((event) => event.data['questionId']);
      expect(new Set(questionIds).size).toBe(2);
    });

    it("lists topics with rounds per level, refuses bad lists, and plays only the room's topics (08 §8.1)", async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const room = await roomWith(host, friend);
      expect(room.topics).toEqual([]);

      const listed = (await host.topics('VAULT').expect(200)).body as { items: { slug: string }[] };
      // Vault lines are difficulty 2: EASY in the dev config's levels.
      expect(listed.items.find((item) => item.slug === topic)).toEqual({
        slug: topic,
        name: expect.stringContaining(topic) as string,
        counts: { MIXED: 2, EASY: 2, MEDIUM: 0, HARD: 0 },
      });
      expect(listed.items.map((item) => item.slug)).not.toContain(emptyTopics[0]);
      await host.topics('NOT_A_GAME').expect(400);

      for (const topics of [['mars-league'], [topic, topic], [topic, ...emptyTopics]]) {
        await host
          .update(room.id, { topics })
          .expect(400)
          .expect((res) => expect(res.body.code).toBe('INVALID_TOPICS'));
      }
      await host.update(room.id, { topics: [emptyTopics[0]] }).expect(200);
      await host
        .start(room.id)
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('NOT_ENOUGH_CONTENT'));

      const updated = (await host.update(room.id, { topics: [topic] }).expect(200)).body as RoomBody;
      expect(updated.topics).toEqual([topic]);
      await friend.waitFor('room:updated', (event) => (event.data['room'] as RoomBody).topics.includes(topic));
      const battleId = ((await host.start(room.id).expect(202)).body as { battleId: string }).battleId;
      for (const player of [host, friend]) {
        await player.waitFor('battle:found', (event) => event.battleId === battleId);
        await player.send('battle:ready', { battleId });
      }
      await friend.waitFor('round:start', (event) => event.battleId === battleId);
      await friend.send('vault:try', { battleId, roundNo: 1, answers: [11, 6, 23, 3] });
      const result = await friend.waitFor('round:result', (event) => event.battleId === battleId);
      expect(taggedVaultIds).toContain(result.data['questionId']);
      await friend.waitFor('battle:completed', (event) => event.battleId === battleId);

      // Earlier room:updated events were in the lobby too, so ask the room itself until the battle is over.
      while (((await host.get(room.id).expect(200)).body as RoomBody).currentBattleId !== null) {
        await new Promise((resolve) => setTimeout(resolve, 20));
      }
      const general = (await host.update(room.id, { topics: [] }).expect(200)).body as RoomBody;
      expect(general.topics).toEqual([]);
    });

    it('decides the last seat, a join during a start, and a double start one at a time', async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const [first, second] = [await connectPlayer(), await connectPlayer()];
      const room = await roomWith(host, friend);
      const seats = await Promise.all([first.join(room.code), second.join(room.code)]);
      expect(seats.map((res) => res.status).sort()).toEqual([200, 409]);
      expect(seats.find((res) => res.status === 409)?.body.code).toBe('ROOM_FULL');

      const starts = await Promise.all([host.start(room.id), host.start(room.id)]);
      expect(starts.map((res) => res.status)).toEqual([202, 202]);
      expect(starts[0].body.battleId).toBe(starts[1].body.battleId);

      const other = await connectPlayer();
      const host2 = await connectPlayer();
      const room2 = await roomWith(host2, other);
      const late = await connectPlayer();
      const [started, joined] = await Promise.all([host2.start(room2.id), late.join(room2.code)]);
      expect(started.status).toBe(202);
      if (joined.status === 200) {
        const found = await late.waitFor('battle:found');
        expect(found.data['players']).toHaveLength(3);
      } else {
        expect(joined.body.code).toBe('ROOM_NOT_IN_LOBBY');
      }
    });

    it('passes the host on when the host leaves, removes a member, and closes when the last one leaves', async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const third = await connectPlayer();
      const room = await roomWith(host, friend, third);
      await host.leave(room.id, host.userId).expect(204);
      const afterHost = (await friend.get(room.id).expect(200)).body as RoomBody;
      expect(afterHost.host.id).toBe(friend.userId);
      await host.create().expect(201);

      await friend.leave(room.id, third.userId).expect(204);
      await third.waitFor('room:removed', (event) => event.roomId === room.id);
      await third.get(room.id).expect(404);
      await friend.leave(room.id, friend.userId).expect(204);
      await friend.get(room.id).expect(404);
      await friend.join(room.code).expect(404);
    });

    it('lets the host close the room for everyone', async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const room = await roomWith(host, friend);
      await friend.close(room.id).expect(403);
      await host.close(room.id).expect(204);
      const closed = await friend.waitFor('room:closed', (event) => event.roomId === room.id);
      expect(closed.data).toMatchObject({ reason: 'HOST_CLOSED' });
      await friend.create().expect(201);
    });
  });

  describe('IMPOSTER in a room of four', () => {
    beforeAll(() => startApp(60_000, 4));
    afterAll(() => app.close());

    it('refuses matchmaking and three players, then plays a round: clues in turn, votes, the catch, the last guess', async () => {
      const host = await connectPlayer();
      await host
        .queue('IMPOSTER')
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('GAME_TYPE_UNAVAILABLE'));
      const [second, third, fourth] = [await connectPlayer(), await connectPlayer(), await connectPlayer()];
      const room = (await host.create('IMPOSTER').expect(201)).body as RoomBody;
      for (const player of [second, third]) await player.join(room.code).expect(200);
      await host
        .start(room.id)
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('GAME_TYPE_PLAYER_COUNT'));
      await fourth.join(room.code).expect(200);
      // The secret is difficulty 2: IMPOSTER keeps its own selection, so a HARD room still starts (08 §18.7).
      await host.update(room.id, { difficultyLevel: 'HARD' }).expect(200);

      const battleId = ((await host.start(room.id).expect(202)).body as { battleId: string }).battleId;
      const players = [host, second, third, fourth];
      const byParticipant = new Map<string, Player>();
      for (const player of players) {
        const found = await player.waitFor('battle:found', (event) => event.battleId === battleId);
        byParticipant.set(found.data['youParticipantId'] as string, player);
        await player.send('battle:ready', { battleId });
      }
      const ofBattle = (event: ServerEvent) => event.battleId === battleId;
      const starts = await Promise.all(players.map((player) => player.waitFor('round:start', ofBattle)));
      const imposterStarts = starts.filter((start) => start.data['isImposter'] === true);
      expect(imposterStarts).toHaveLength(1);
      // Everyone but the imposter sees the secret; the imposter sees nothing of it (08 §18.3).
      const imposterIndex = starts.indexOf(imposterStarts[0]);
      starts.forEach((start, index) => {
        if (index === imposterIndex) expect(start.data['secret']).toBeUndefined();
        else expect(Object.values(imposter.secret.names)).toContain((start.data['secret'] as { name: string }).name);
      });
      const order = starts[0].data['order'] as string[];
      expect(order).toHaveLength(4);
      const imposterId = [...byParticipant].find(([, player]) => player === players[imposterIndex])?.[0] ?? '';
      const liar = players[imposterIndex];

      for (const [index, participantId] of order.entries()) {
        const player = byParticipant.get(participantId) as Player;
        await host.waitFor(
          'imposter:turn',
          (event) => ofBattle(event) && event.data['participantId'] === participantId,
        );
        if (index === 0) {
          const someoneElse = byParticipant.get(order[1]) as Player;
          expect(await someoneElse.send('imposter:clue', { battleId, roundNo: 1, text: 'tall' })).toMatchObject({
            accepted: false,
            code: 'NOT_YOUR_TURN',
          });
          // Any player's name is refused, by a distinctive word alone too, and the turn stays.
          expect(
            await player.send('imposter:clue', { battleId, roundNo: 1, text: `plays like ${imposter.otherWord}` }),
          ).toMatchObject({ accepted: false, code: 'CLUE_NAMES_A_PLAYER' });
          // Punctuation stuck to the name hides nothing.
          expect(
            await player.send('imposter:clue', { battleId, roundNo: 1, text: `(${imposter.otherWord}).` }),
          ).toMatchObject({ accepted: false, code: 'CLUE_NAMES_A_PLAYER' });
        }
        expect(
          await player.send('imposter:clue', { battleId, roundNo: 1, text: 'Argentina, number 10' }),
        ).toMatchObject({ accepted: true });
      }
      const clues = host.events.filter((event) => event.type === 'imposter:clue' && ofBattle(event));
      expect(clues.map((event) => event.data['text'])).toEqual(Array(4).fill('Argentina, number 10'));

      await host.waitFor('imposter:vote-open', ofBattle);
      const innocentId = order.find((id) => id !== imposterId) ?? '';
      for (const [participantId, player] of byParticipant) {
        const target = participantId === imposterId ? innocentId : imposterId;
        expect(await player.send('imposter:vote', { battleId, roundNo: 1, participantId: target })).toMatchObject({
          accepted: true,
        });
      }
      const revealed = await host.waitFor('imposter:revealed', ofBattle);
      expect(revealed.data).toMatchObject({ imposterId, caught: true });

      const innocent = byParticipant.get(innocentId) as Player;
      expect(await innocent.send('imposter:guess', { battleId, roundNo: 1, answer: { text: 'anyone' } })).toMatchObject(
        { accepted: false, code: 'NOT_THE_IMPOSTER' },
      );
      expect(
        await liar.send('imposter:guess', { battleId, roundNo: 1, answer: { text: imposter.secret.names.en } }),
      ).toMatchObject({ accepted: true, data: { result: 'RIGHT' } });

      const result = await host.waitFor('round:result', ofBattle);
      expect(result.data['reveal']).toMatchObject({
        secret: { name: expect.stringContaining(imposter.secret.externalRef.slice(-8)) },
        imposterId,
        caught: true,
        guess: { right: true },
      });
      // Three right votes (1 each, none alone) against the imposter's right guess (2): the imposter wins.
      const completed = await liar.waitFor('battle:completed', ofBattle);
      expect(completed.data).toMatchObject({ endReason: 'COMPLETED', you: { placement: 1, score: 2 } });
    });
  });

  describe('EXCLUSIVE in a room of three', () => {
    beforeAll(() => startApp(60_000, 3));
    afterAll(() => app.close());

    it('refuses matchmaking and two players, then plays: a captain picks, secret entries, a read, the reveal, every player captain once', async () => {
      const host = await connectPlayer();
      await host
        .queue('EXCLUSIVE')
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('GAME_TYPE_UNAVAILABLE'));
      const [second, third] = [await connectPlayer(), await connectPlayer()];
      const room = (await host.create('EXCLUSIVE').expect(201)).body as RoomBody;
      await second.join(room.code).expect(200);
      await host
        .start(room.id)
        .expect(409)
        .expect((res) => expect(res.body.code).toBe('GAME_TYPE_PLAYER_COUNT'));
      await third.join(room.code).expect(200);

      const battleId = ((await host.start(room.id).expect(202)).body as { battleId: string }).battleId;
      const players = [host, second, third];
      const byParticipant = new Map<string, Player>();
      for (const player of players) {
        const found = await player.waitFor('battle:found', (event) => event.battleId === battleId);
        byParticipant.set(found.data['youParticipantId'] as string, player);
        await player.send('battle:ready', { battleId });
      }
      const ofBattle = (event: ServerEvent) => event.battleId === battleId;
      const idOf = (player: Player) => [...byParticipant].find(([, other]) => other === player)?.[0] ?? '';
      const names = (list: number, ...indexes: number[]) => indexes.map((i) => exclusive.lists[list][i].names.en);

      // ---- round 1 ----
      const starts = await Promise.all(players.map((player) => player.waitFor('round:start', ofBattle)));
      const order = starts[0].data['order'] as string[];
      expect(order).toHaveLength(3);
      const captain = byParticipant.get(starts[0].data['captainId'] as string) as Player;
      expect(starts[0].data['captainId']).toBe(order[0]);
      const lists = starts[0].data['lists'] as { title: string; answerCount: number }[];
      expect(lists.map((list) => list.answerCount)).toEqual([10, 9, 8]);
      const [a, b, c] = [captain, ...players.filter((player) => player !== captain)];

      expect(await b.send('exclusive:pick', { battleId, roundNo: 1, list: 0 })).toMatchObject({
        accepted: false,
        code: 'NOT_CAPTAIN',
      });
      expect(await b.send('exclusive:write', { battleId, roundNo: 1, slot: 0, answer: { text: 'x' } })).toMatchObject({
        accepted: false,
        code: 'NOT_WRITING',
      });
      expect(await captain.send('exclusive:pick', { battleId, roundNo: 1, list: 0 })).toMatchObject({ accepted: true });
      const picked = await host.waitFor('exclusive:picked', ofBattle);
      expect(picked.data).toMatchObject({
        list: 0,
        answerCount: 10,
        auto: false,
        slots: 3,
        readSlot: 2,
        readsPerRound: 1,
      });

      const write = (player: Player, slot: number, text: string) =>
        player.send('exclusive:write', { battleId, roundNo: 1, slot, answer: { text } });
      expect(await write(a, 5, 'x')).toMatchObject({ accepted: false, code: 'INVALID_SLOT' });
      // a: one exclusive and one clash; b: the same clash, a name from another list (wrong), and a read on a;
      // c: the clash too, and an exclusive of its own.
      expect(await write(a, 0, names(0, 0)[0])).toMatchObject({
        accepted: true,
        data: { entries: [{ slot: 0, kind: 'NAME' }] },
      });
      await write(a, 1, names(0, 1)[0]);
      await write(b, 0, names(0, 1)[0]);
      await write(b, 1, names(1, 0)[0]);
      expect(
        await b.send('exclusive:read', { battleId, roundNo: 1, targetId: idOf(a), answer: { text: names(0, 0)[0] } }),
      ).toMatchObject({ accepted: true });
      expect(await write(b, 2, 'x')).toMatchObject({ accepted: false, code: 'SLOT_IS_READ' });
      await write(c, 0, names(0, 1)[0]);
      await write(c, 1, names(0, 2)[0]);
      expect(
        await a.send('exclusive:read', { battleId, roundNo: 1, targetId: idOf(a), answer: { text: 'x' } }),
      ).toMatchObject({
        accepted: false,
        code: 'INVALID_TARGET',
      });

      // What the others saw: counts only, and a reconnecting player's snapshot holds only their own slots (08 §23.2).
      for (const event of host.events.filter((event) => event.type === 'exclusive:progress')) {
        expect(Object.keys(event.data).sort()).toEqual(['filled', 'locked', 'participantId', 'roundNo']);
      }
      const resync = (await c.send('battle:resync', { battleId, lastSeq: 0 })) as unknown as {
        accepted: boolean;
        snapshot: object;
      };
      expect(resync.accepted).toBe(true);
      const snapshot = JSON.stringify(resync.snapshot);
      expect(snapshot).toContain(names(0, 2)[0]);
      for (const text of [names(0, 0)[0], names(1, 0)[0]]) expect(snapshot).not.toContain(text);
      // Before the reveal, no player's events carry a name only another player wrote.
      const seenBy = (player: Player) => JSON.stringify(player.events.map((event) => event.data));
      expect(seenBy(a)).not.toContain(names(0, 2)[0]);
      expect(seenBy(a)).not.toContain(names(1, 0)[0]);
      expect(seenBy(b)).not.toContain(names(0, 2)[0]);
      expect(seenBy(c)).not.toContain(names(1, 0)[0]);

      for (const player of players)
        expect(await player.send('exclusive:lock', { battleId, roundNo: 1 })).toMatchObject({ accepted: true });
      expect(await write(a, 0, 'late')).toMatchObject({ accepted: false });
      const result = await host.waitFor('round:result', (event) => ofBattle(event) && event.data['roundNo'] === 1);
      const reveal = result.data['reveal'] as {
        rows: {
          kind: string;
          entity?: { name: string };
          participantIds: string[];
          targetId?: string;
          points: Record<string, number>;
        }[];
        unsaid: unknown[];
        title: string;
      };
      const kindsInOrder = reveal.rows.map((row) => row.kind);
      expect(kindsInOrder.filter((kind) => kind === 'BURNED')).toHaveLength(1);
      expect(kindsInOrder.filter((kind) => kind === 'CLASH')).toHaveLength(1);
      expect(kindsInOrder.filter((kind) => kind === 'EXCLUSIVE')).toHaveLength(1);
      expect(kindsInOrder.slice(-2)).toEqual(['WRONG', 'READ_HIT']);
      expect(reveal.unsaid.length).toBeGreaterThan(0);
      const points = Object.fromEntries(
        (result.data['points'] as { participantId: string; points: number }[]).map((p) => [p.participantId, p.points]),
      );
      // a: its exclusive was burned, its clash scores 0; b: clash 0, wrong -1, read +3; c: clash 0, exclusive +2.
      expect(points).toEqual({ [idOf(a)]: 0, [idOf(b)]: 2, [idOf(c)]: 2 });
      expect(reveal.rows.find((row) => row.kind === 'WRONG')?.entity?.name).toBe(names(1, 0)[0]);

      // ---- rounds 2 and 3: the captain rotates through the order, everyone locks at once ----
      for (const roundNo of [2, 3]) {
        const start = await host.waitFor(
          'round:start',
          (event) => ofBattle(event) && event.data['roundNo'] === roundNo,
        );
        expect(start.data['captainId']).toBe(order[roundNo - 1]);
        const roundCaptain = byParticipant.get(order[roundNo - 1]) as Player;
        expect(await roundCaptain.send('exclusive:pick', { battleId, roundNo, list: 1 })).toMatchObject({
          accepted: true,
        });
        for (const player of players) await player.send('exclusive:lock', { battleId, roundNo });
        await host.waitFor('round:result', (event) => ofBattle(event) && event.data['roundNo'] === roundNo);
      }
      const completed = await b.waitFor('battle:completed', ofBattle);
      expect(completed.data).toMatchObject({ endReason: 'COMPLETED' });
    });
  });

  describe('with a short idle timeout', () => {
    beforeAll(() => startApp(800));
    afterAll(() => app.close());

    it('closes a room nobody touches and frees its members', async () => {
      const host = await connectPlayer();
      const friend = await connectPlayer();
      const room = await roomWith(host, friend);
      const closed = await host.waitFor('room:closed', (event) => event.roomId === room.id, 5_000);
      expect(closed.data).toMatchObject({ reason: 'IDLE' });
      await friend.get(room.id).expect(404);
      await friend.create().expect(201);
    });
  });
});
