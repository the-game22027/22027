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
import { bundle, siegeFixture } from '../support/question-bundles';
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

interface CellCoord {
  row: number;
  col: number;
}

describe('SIEGE battles (e2e)', () => {
  let app: NestExpressApplication;
  let url: string;
  const sockets: Socket[] = [];
  const fixture = siegeFixture();

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(testConfig()), QuestionBankCliModule],
    }).compile();
    await moduleRef.init();
    const version = `siege-e2e-${randomUUID()}`;
    await moduleRef
      .get(ImportQuestionBundle)
      .importBundle(
        bundle(version, [fixture.line(`test:${randomUUID()}`), fixture.line(`test:${randomUUID()}`)], fixture.entities),
      );
    await moduleRef.get(QuestionBankFacade).publishQuestionsOfBundle(version);
    await moduleRef.close();

    const configPath = writeBattleConfigFile((json) => {
      const cfg = json as {
        engine: Record<string, number>;
        matchmaking: Record<string, unknown>;
        bots: { profiles: Record<string, Record<string, unknown>> };
        gameTypes: Record<string, Record<string, unknown>>;
      };
      cfg.engine = {
        readyTimeoutMs: 5_000,
        latencyGraceMs: 50,
        betweenRoundsMs: 50,
        betweenSegmentsMs: 50,
        reconnectGraceMs: 500,
      };
      cfg.matchmaking = {
        ...cfg.matchmaking,
        botFallbackAfterMs: 100,
        tickMs: 20,
        queueDisconnectGraceMs: 100,
        singleGameQueues: true,
      };
      cfg.bots.profiles = {
        only: {
          ...cfg.bots.profiles['rookie'],
          knowsAnswerByDifficulty: [1, 1, 1, 1, 1],
          guessChance: 1,
          buzzAtShareOfSteps: { min: 0, max: 0 },
          reactionDelayMs: { min: 10, max: 10 },
          typingDelayMs: { min: 20, max: 20 },
        },
      };
      Object.assign(cfg.gameTypes['SIEGE'] ?? {}, {
        roundCount: 1,
        turnMs: 700,
        maxTurns: 25,
        rps: { pickMs: 600, maxReplays: 2, revealMs: 50, botPickDelayMs: { min: 20, max: 20 } },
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
      startRoom: (roomId: string) => auth(http().post(`/v1/battle-rooms/${roomId}/start`)).send({}),
    };
  };

  it('plays a complete SIEGE battle against a bot via singleGameQueues to TRAPPED', async () => {
    const human = await connectPlayer();
    expect((await human.send('matchmaking:join', { gameType: 'SIEGE' })).accepted).toBe(true);

    const found = await human.waitFor('battle:found');
    const battleId = found.battleId as string;
    const youId = found.data['youParticipantId'] as string;
    expect(found.data['gameType']).toBe('SIEGE');
    expect((found.data['config'] as Record<string, unknown>)['turnMs']).toBe(700);

    expect((await human.send('battle:ready', { battleId })).accepted).toBe(true);

    // Handle RPS (replay on tie until round:start arrives).
    let pickedAttempt = 0;
    const deadline = Date.now() + 8_000;
    while (!human.events.some((e) => e.type === 'round:start')) {
      const rpsStarts = human.events.filter((e) => e.type === 'battle:rps-start');
      const latest = rpsStarts.at(-1);
      if (latest && (latest.data['attempt'] as number) > pickedAttempt) {
        pickedAttempt = latest.data['attempt'] as number;
        await human.send('battle:rps-pick', { battleId, attempt: pickedAttempt, choice: 'ROCK' });
      }
      if (Date.now() > deadline) throw new Error('Timed out waiting for round:start');
      await new Promise((r) => setTimeout(r, 20));
    }

    const roundStart = await human.waitFor('round:start');
    expect(roundStart.data['gameType']).toBe('SIEGE');
    const board = roundStart.data['board'] as { size: number; cells: unknown[] };
    expect(board.size).toBe(3);
    expect(board.cells).toHaveLength(9);

    // Play every human turn until battle completes.
    let actedTurn = 0;
    let answerCursor = 0;
    const playDeadline = Date.now() + 10_000;
    while (!human.events.some((e) => e.type === 'battle:completed')) {
      const myTurns = human.events.filter(
        (e) => e.type === 'siege:turn' && e.data['participantId'] === youId && (e.data['turnNo'] as number) > actedTurn,
      );
      const nextTurn = myTurns[0];
      if (nextTurn) {
        actedTurn = nextTurn.data['turnNo'] as number;
        const reachable = nextTurn.data['reachable'] as CellCoord[];
        const player = fixture.players[answerCursor % fixture.players.length];
        answerCursor += 1;
        await human.send('siege:move', {
          battleId,
          roundNo: 1,
          cell: reachable[0],
          answer: { text: player.names.en },
        });
      }
      if (Date.now() > playDeadline) {
        throw new Error(`Bot SIEGE battle did not finish; events=${human.events.map((e) => e.type).join(',')}`);
      }
      await new Promise((r) => setTimeout(r, 20));
    }

    const result = await human.waitFor('round:result');
    expect((result.data['reveal'] as Record<string, unknown>)['outcome']).toBe('TRAPPED');
    const completed = await human.waitFor('battle:completed');
    expect(completed.data['endReason']).toBe('COMPLETED');
    expect(completed.data['placements']).toHaveLength(2);
  });

  it('plays a two-human SIEGE room covering refusals, resync, already-used, wrong, timeout, and trapped', async () => {
    const host = await connectPlayer();
    const guest = await connectPlayer();
    const room = (await host.createRoom('SIEGE').expect(201)).body as { id: string; code: string };
    await guest.joinRoom(room.code).expect(200);
    const battleId = ((await host.startRoom(room.id).expect(202)).body as { battleId: string }).battleId;

    const hostFound = await host.waitFor('battle:found', (e) => e.battleId === battleId);
    const guestFound = await guest.waitFor('battle:found', (e) => e.battleId === battleId);
    const hostId = hostFound.data['youParticipantId'] as string;
    const guestId = guestFound.data['youParticipantId'] as string;

    await host.send('battle:ready', { battleId });
    await guest.send('battle:ready', { battleId });

    // Host throws ROCK, guest throws SCISSORS -> host wins RPS deterministically!
    await host.waitFor('battle:rps-start');
    await guest.waitFor('battle:rps-start');
    await host.send('battle:rps-pick', { battleId, attempt: 1, choice: 'ROCK' });
    await guest.send('battle:rps-pick', { battleId, attempt: 1, choice: 'SCISSORS' });

    const roundStart = await host.waitFor('round:start');
    expect(roundStart.data['firstMoverId']).toBe(hostId);
    const firstTurn = await host.waitFor('siege:turn', (e) => e.data['turnNo'] === 1);
    expect(firstTurn.data['participantId']).toBe(hostId);

    // Refusals do not spend the turn: NOT_YOUR_TURN, CELL_NOT_REACHABLE (diagonal & out-of-bounds), EMPTY_ANSWER.
    expect(
      await guest.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 0, col: 1 },
        answer: { text: fixture.players[0].names.en },
      }),
    ).toMatchObject({ accepted: false, code: 'NOT_YOUR_TURN' });
    expect(
      await host.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 1, col: 1 },
        answer: { text: fixture.players[0].names.en },
      }),
    ).toMatchObject({ accepted: false, code: 'CELL_NOT_REACHABLE' });
    expect(
      await host.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 9, col: 9 },
        answer: { text: fixture.players[0].names.en },
      }),
    ).toMatchObject({ accepted: false, code: 'CELL_NOT_REACHABLE' });
    expect(
      await host.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 1, col: 2 },
        answer: { text: '   ' },
      }),
    ).toMatchObject({ accepted: false, code: 'EMPTY_ANSWER' });

    // Turn 1 (host): right move (2,2)->(1,2) naming player 0
    expect(
      await host.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 1, col: 2 },
        answer: { text: fixture.players[0].names.en },
      }),
    ).toMatchObject({ accepted: true });
    const moved1 = await guest.waitFor('siege:moved', (e) => e.data['turnNo'] === 1);
    expect(moved1.data).toMatchObject({
      participantId: hostId,
      from: { row: 2, col: 2 },
      to: { row: 1, col: 2 },
    });

    // Mid-turn resync returns exact public snapshot before guest moves on turn 2.
    await guest.waitFor('siege:turn', (e) => e.data['turnNo'] === 2);
    const resync = await guest.send('battle:resync', { battleId });
    expect(resync.accepted).toBe(true);
    const currentRound = (resync.snapshot as Record<string, unknown>)['currentRound'] as Record<string, unknown>;
    expect(currentRound).toMatchObject({
      roundNo: 1,
      phase: 'PLAYING',
      turnOf: guestId,
      turnNo: 2,
      positions: { [hostId]: { row: 1, col: 2 }, [guestId]: { row: 0, col: 0 } },
    });
    expect(currentRound['usedNames']).toHaveLength(1);
    expect((currentRound['closedBy'] as unknown[])[8]).toBe(hostId);

    // Turn 2 (guest): reuses player 0 on (0,1) -> PLAYER_ALREADY_USED, burns (0,1), guest stays at (0,0)
    expect(
      await guest.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 0, col: 1 },
        answer: { text: fixture.players[0].names.en },
      }),
    ).toMatchObject({ accepted: true });
    const usedMiss = await host.waitFor('siege:missed', (e) => e.data['turnNo'] === 2);
    expect(usedMiss.data).toMatchObject({
      participantId: guestId,
      cell: { row: 0, col: 1 },
      reason: 'PLAYER_ALREADY_USED',
      usedName: fixture.players[0].names.ar,
    });

    // Turn 3 (host): wrong answer on (0,2) -> WRONG, burns (0,2), shows text
    await host.waitFor('siege:turn', (e) => e.data['turnNo'] === 3);
    expect(
      await host.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 0, col: 2 },
        answer: { text: 'NotARealPlayerXYZ' },
      }),
    ).toMatchObject({ accepted: true });
    const wrongMiss = await guest.waitFor('siege:missed', (e) => e.data['turnNo'] === 3);
    expect(wrongMiss.data).toMatchObject({
      participantId: hostId,
      cell: { row: 0, col: 2 },
      reason: 'WRONG',
      text: 'NotARealPlayerXYZ',
    });

    // Turn 4 (guest): times out -> TIMEOUT burns guest's only remaining neighbour (1,0)!
    await guest.waitFor('siege:turn', (e) => e.data['turnNo'] === 4);
    const timeoutMiss = await host.waitFor('siege:missed', (e) => e.data['turnNo'] === 4);
    expect(timeoutMiss.data).toMatchObject({
      participantId: guestId,
      cell: { row: 1, col: 0 },
      reason: 'TIMEOUT',
    });

    // Turn 5 (host): moves (1,2)->(1,1) -> next turn starts for guest at (0,0) with 0 reachable cells -> TRAPPED!
    await host.waitFor('siege:turn', (e) => e.data['turnNo'] === 5);
    expect(
      await host.send('siege:move', {
        battleId,
        roundNo: 1,
        cell: { row: 1, col: 1 },
        answer: { text: fixture.players[1].names.en },
      }),
    ).toMatchObject({ accepted: true });

    const roundResult = await host.waitFor('round:result');
    expect(roundResult.data['winnerParticipantIds']).toEqual([hostId]);
    const reveal = roundResult.data['reveal'] as Record<string, unknown>;
    expect(reveal['outcome']).toBe('TRAPPED');
    expect(reveal['trappedId']).toBe(guestId);
    const answers = reveal['answers'] as Record<string, string[]>;
    // Burnt cells are index 1 ((0,1)), 2 ((0,2)), and 3 ((1,0)), each showing up to 2 right names.
    expect(Object.keys(answers).sort()).toEqual(['1', '2', '3']);
    expect(answers['1']).toHaveLength(2);

    const completed = await host.waitFor('battle:completed');
    expect(completed.data['endReason']).toBe('COMPLETED');
  });

  it('refuses to start a SIEGE room with 3 players (GAME_TYPE_PLAYER_COUNT)', async () => {
    const host = await connectPlayer();
    const second = await connectPlayer();
    const third = await connectPlayer();
    const room = (await host.createRoom('SIEGE').expect(201)).body as { id: string; code: string };
    await second.joinRoom(room.code).expect(200);
    await third.joinRoom(room.code).expect(200);
    await host
      .startRoom(room.id)
      .expect(409)
      .expect((res) => expect((res.body as { code: string }).code).toBe('GAME_TYPE_PLAYER_COUNT'));
  });
});
