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
import { writeBattleConfigFile } from '../support/battle-config';
import { bundle, whoHoldsFixture } from '../support/question-bundles';
import { devSignIn } from '../support/sign-in';
import { createApiTestApp, testConfig } from '../support/test-app';

interface ServerEvent {
  type: string;
  battleId?: string;
  seq?: number;
  data: Record<string, unknown>;
}

interface Ack {
  accepted: boolean;
  code?: string;
  data?: Record<string, unknown>;
  snapshot?: Record<string, unknown>;
}

describe('WHO_HOLDS private room (e2e)', () => {
  let app: NestExpressApplication;
  let url: string;
  const sockets: Socket[] = [];
  const fixture = whoHoldsFixture();

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(testConfig()), QuestionBankCliModule],
    }).compile();
    await moduleRef.init();
    const version = `whoholds-e2e-${randomUUID()}`;
    await moduleRef
      .get(ImportQuestionBundle)
      .importBundle(
        bundle(
          version,
          [fixture.line(`test:${randomUUID()}`), fixture.line(`test:${randomUUID()}`)],
          fixture.entities,
          undefined,
          { cards: fixture.cards, facts: fixture.facts },
        ),
      );
    await moduleRef.get(QuestionBankFacade).publishQuestionsOfBundle(version);
    await moduleRef.close();

    const configPath = writeBattleConfigFile((json) => {
      const cfg = json as {
        engine: Record<string, number>;
        gameTypes: Record<string, Record<string, unknown>>;
      };
      cfg.engine = {
        readyTimeoutMs: 5_000,
        latencyGraceMs: 50,
        betweenRoundsMs: 50,
        betweenSegmentsMs: 50,
        reconnectGraceMs: 500,
      };
      Object.assign(cfg.gameTypes['WHO_HOLDS'] ?? {}, {
        pickMs: 10_000,
        chooseMs: 5_000,
        repickMs: 5_000,
        flipMs: 60,
        survivalGraceMs: 120,
        wrongLockMs: 250,
        maxMatchMs: 60_000,
        starAt: 6,
      });
    });

    app = await createApiTestApp(testConfig({ BATTLE_CONFIG_PATH: configPath }));
    await app.listen(0);
    url = `http://127.0.0.1:${String((app.getHttpServer().address() as AddressInfo).port)}`;
  });

  afterEach(() => sockets.splice(0).forEach((socket) => socket.close()));
  afterAll(async () => app.close());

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
    const auth = (req: request.Test) => req.set('Authorization', `Bearer ${session.accessToken}`);
    const send = (event: string, payload: Record<string, unknown>) =>
      socket.emitWithAck(event, { clientMsgId: randomUUID(), ...payload }) as Promise<Ack>;
    const waitFor = async (type: string, match: (event: ServerEvent) => boolean = () => true, ms = 6_000) => {
      const deadline = Date.now() + ms;
      for (;;) {
        const found = events.find((e) => e.type === type && match(e));
        if (found) return found;
        if (Date.now() > deadline) throw new Error(`No ${type}; got ${events.map((e) => e.type).join(', ')}`);
        await new Promise((r) => setTimeout(r, 15));
      }
    };
    return {
      userId: session.userId,
      socket,
      events,
      send,
      waitFor,
      createRoom: (gameType: string) => auth(http().post('/v1/battle-rooms')).send({ gameType }),
      joinRoom: (code: string) => auth(http().post('/v1/battle-rooms/join')).send({ code }),
      updateRoom: (roomId: string, body: Record<string, unknown>) =>
        auth(http().patch(`/v1/battle-rooms/${roomId}`)).send(body),
      startRoom: (roomId: string) => auth(http().post(`/v1/battle-rooms/${roomId}/start`)),
      joinMatchmaking: (gameType: string) => auth(http().post('/v1/battles/matchmaking')).send({ gameType }),
    };
  };

  function findFittingPlayerName(condIds: string[], exclude: Set<string>): string {
    const index = fixture.players.findIndex((player, idx) => {
      if (exclude.has(player.names.en)) return false;
      const fact = fixture.facts[idx];
      return condIds.every((id) => {
        if (id === 'honour:ballon-dor') return fact.profile.ballonDor >= 1;
        if (id === 'honour:ucl-winner') return (fact.profile.uclTitles ?? 0) >= 1;
        if (id === 'honour:world-cup-champion') return fact.profile.worldCupStatus === 'CHAMPION';
        return fact.cards.includes(id);
      });
    });
    if (index === -1) throw new Error(`No fitting player for ${condIds.join(', ')}`);
    const name = fixture.players[index].names.en;
    exclude.add(name);
    return name;
  }

  it('refuses WHO_HOLDS in matchmaking and mixed with another game in room setup (GAME_PLAYS_ALONE)', async () => {
    const host = await connectPlayer();
    const mmRes = await host.joinMatchmaking('WHO_HOLDS').expect(409);
    expect(mmRes.body.code).toBe('GAME_TYPE_UNAVAILABLE');

    const wsMm = await host.send('matchmaking:join', { gameType: 'WHO_HOLDS' });
    expect(wsMm).toMatchObject({ accepted: false, code: 'GAME_TYPE_UNAVAILABLE' });

    const created = await host.createRoom('WHO_HOLDS').expect(201);
    const mixed = await host
      .updateRoom(created.body.id as string, {
        segments: [
          { gameType: 'WHO_HOLDS', roundCount: 1 },
          { gameType: 'BUZZER', roundCount: 3 },
        ],
      })
      .expect(400);
    expect(mixed.body.code).toBe('GAME_PLAYS_ALONE');
  });

  it('plays a 3-player room from pick through refusals, wrong lock, right catch, survival, star, resync, and host end', async () => {
    const [host, p2, p3] = [await connectPlayer(), await connectPlayer(), await connectPlayer()];
    const players = [host, p2, p3];
    const room = (await host.createRoom('WHO_HOLDS').expect(201)).body as { id: string; code: string };
    await p2.joinRoom(room.code).expect(200);
    await p3.joinRoom(room.code).expect(200);
    const battleId = ((await host.startRoom(room.id).expect(202)).body as { battleId: string }).battleId;

    const found = await host.waitFor('battle:found', (e) => e.battleId === battleId);
    const participants = found.data['players'] as { participantId: string; user: { id: string } }[];
    const idOf = (p: typeof host) => participants.find((entry) => entry.user.id === p.userId)!.participantId;

    for (const p of players) expect(await p.send('battle:ready', { battleId })).toMatchObject({ accepted: true });
    await host.waitFor('round:start', (e) => e.battleId === battleId);

    // Refusals in order on host's seat
    const hostConds = await host.waitFor('whoHolds:conditions', (e) => e.battleId === battleId);
    const hostCondIds = (hostConds.data['conditions'] as { id: string }[]).map((c) => c.id);
    expect(
      await host.send('whoHolds:pick', { battleId, roundNo: 1, answer: { text: 'nobody-real-xyz' } }),
    ).toMatchObject({ accepted: false, code: 'PLAYER_NOT_FOUND' });
    expect(
      await host.send('whoHolds:pick', { battleId, roundNo: 1, answer: { text: fixture.incomplete.names.en } }),
    ).toMatchObject({ accepted: false, code: 'PLAYER_FACTS_INCOMPLETE' });
    expect(
      await host.send('whoHolds:pick', { battleId, roundNo: 1, answer: { text: fixture.obscure.names.en } }),
    ).toMatchObject({ accepted: false, code: 'PLAYER_TOO_OBSCURE' });

    // Resync during PICKING restores pendingConditions
    const pickResync = await p2.send('battle:resync', { battleId, lastSeq: 0 });
    expect(pickResync.accepted).toBe(true);
    expect((pickResync.snapshot?.['currentRound'] as Record<string, unknown>)['pendingConditions']).not.toBeNull();

    // Pick valid players for all 3 seats and show condition 0
    const used = new Set<string>();
    const chosenNameByPlayer = new Map<typeof host, string>();
    for (const p of players) {
      const condEv = await p.waitFor('whoHolds:conditions', (e) => e.battleId === battleId);
      const ids = (condEv.data['conditions'] as { id: string }[]).map((c) => c.id);
      const name = p === host ? findFittingPlayerName(hostCondIds, used) : findFittingPlayerName(ids, used);
      chosenNameByPlayer.set(p, name);
      const pickAck = await p.send('whoHolds:pick', { battleId, roundNo: 1, answer: { text: name } });
      expect(pickAck.accepted).toBe(true);
      expect(await p.send('whoHolds:show', { battleId, roundNo: 1, condition: 0 })).toMatchObject({ accepted: true });
    }

    await host.waitFor('whoHolds:started', (e) => e.battleId === battleId);

    // Wait for a survival to happen naturally with fast flipMs=60ms & survivalGraceMs=120ms!
    const survived = await host.waitFor('whoHolds:survived', (e) => e.battleId === battleId, 8_000);
    expect(survived.data['entity']).toBeDefined();

    // Wait until p2 and p3 both have active table cards (after any re-pick auto-completes or we check snapshot)
    const playResync = await host.send('battle:resync', { battleId, lastSeq: 0 });
    expect(playResync.accepted).toBe(true);
    const roundSnap = playResync.snapshot?.['currentRound'] as {
      seats: { participantId: string; state: string }[];
      cards: { participantId: string; cardNo: number }[];
      myCard: { entity: { name: string } } | null;
      pendingConditions: { repick: boolean } | null;
    };
    // The first survival may be the host's own card: then the host is re-picking, holds no card and
    // gets new conditions instead (08 §24.3). Either way the resync carries the host's private state.
    const hostSeatState = roundSnap.seats.find((seat) => seat.participantId === idOf(host))?.state;
    if (hostSeatState === 'PICKING') {
      expect(roundSnap.myCard).toBeNull();
      expect(roundSnap.pendingConditions).toMatchObject({ repick: true });
    } else {
      expect(roundSnap.myCard).not.toBeNull();
    }

    // Find a rival card currently on the table from that owner's latest whoHolds:card event
    const pickRivalCard = async (target: typeof host) => {
      const cardEvent = await target.waitFor(
        'whoHolds:card',
        (e) =>
          e.battleId === battleId &&
          e.data['participantId'] === idOf(target) &&
          !target.events.some(
            (ev) =>
              (ev.type === 'whoHolds:named' || ev.type === 'whoHolds:survived') &&
              ev.data['cardNo'] === e.data['cardNo'],
          ),
        8_000,
      );
      return {
        cardNo: cardEvent.data['cardNo'] as number,
        name: (cardEvent.data['entity'] as { name: string }).name,
      };
    };

    const p2Card = await pickRivalCard(p2);
    const wrongName = fixture.players.find((pl) => pl.names.en !== p2Card.name)!.names.en;
    const wrongAck = await host.send('whoHolds:guess', {
      battleId,
      roundNo: 1,
      targetId: idOf(p2),
      cardNo: p2Card.cardNo,
      answer: { text: wrongName },
    });
    expect(wrongAck).toMatchObject({ accepted: true, data: { result: 'WRONG' } });

    // Hand locked immediately after wrong guess
    const lockedAck = await host.send('whoHolds:guess', {
      battleId,
      roundNo: 1,
      targetId: idOf(p2),
      cardNo: p2Card.cardNo,
      answer: { text: p2Card.name },
    });
    expect(lockedAck).toMatchObject({ accepted: false, code: 'HAND_LOCKED' });

    // Wait for lockout (250ms) to expire, then make 2 right guesses as host to reach starAt=6!
    await new Promise((r) => setTimeout(r, 320));
    for (let catchNo = 0; catchNo < 2; catchNo += 1) {
      const target = catchNo === 0 ? p2 : p3;
      const targetCard = await pickRivalCard(target);
      const rightAck = await host.send('whoHolds:guess', {
        battleId,
        roundNo: 1,
        targetId: idOf(target),
        cardNo: targetCard.cardNo,
        answer: { text: targetCard.name },
      });
      if (rightAck.accepted) {
        expect(rightAck.data).toMatchObject({ result: 'RIGHT' });
      } else {
        // If card survived right before guess, retry once on fresh card
        const fresh = await pickRivalCard(target);
        expect(
          await host.send('whoHolds:guess', {
            battleId,
            roundNo: 1,
            targetId: idOf(target),
            cardNo: fresh.cardNo,
            answer: { text: fresh.name },
          }),
        ).toMatchObject({ accepted: true, data: { result: 'RIGHT' } });
      }
    }

    const star = await host.waitFor('whoHolds:star', (e) => e.battleId === battleId, 5_000);
    expect(star.data['counts']).toEqual({ [idOf(host)]: 0, [idOf(p2)]: 0, [idOf(p3)]: 0 });

    // Non-host cannot end
    expect(await p2.send('whoHolds:end', { battleId, roundNo: 1 })).toMatchObject({
      accepted: false,
      code: 'NOT_ROOM_HOST',
    });

    // Host ends
    expect(await host.send('whoHolds:end', { battleId, roundNo: 1 })).toMatchObject({ accepted: true });
    const result = await host.waitFor('round:result', (e) => e.battleId === battleId);
    expect(result.data['endReason']).toBe('HOST_ENDED');
    const completed = await host.waitFor('battle:completed', (e) => e.battleId === battleId);
    expect(completed.data['endReason']).toBe('COMPLETED');
  });

  it('ends with TOO_FEW_PLAYERS when a leaver drops the room below 3', async () => {
    const [host, p2, p3] = [await connectPlayer(), await connectPlayer(), await connectPlayer()];
    const room = (await host.createRoom('WHO_HOLDS').expect(201)).body as { id: string; code: string };
    await p2.joinRoom(room.code).expect(200);
    await p3.joinRoom(room.code).expect(200);
    const battleId = ((await host.startRoom(room.id).expect(202)).body as { battleId: string }).battleId;

    await host.waitFor('battle:found', (e) => e.battleId === battleId);
    for (const p of [host, p2, p3]) await p.send('battle:ready', { battleId });
    await host.waitFor('round:start', (e) => e.battleId === battleId);

    await p3.send('battle:forfeit', { battleId });
    const left = await host.waitFor('whoHolds:left', (e) => e.battleId === battleId);
    expect(left.data['participantId']).toBeDefined();
    const result = await host.waitFor('round:result', (e) => e.battleId === battleId);
    expect(result.data['endReason']).toBe('TOO_FEW_PLAYERS');
    await host.waitFor('battle:completed', (e) => e.battleId === battleId);
  });
});
