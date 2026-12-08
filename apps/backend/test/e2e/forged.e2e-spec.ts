import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import type { AddressInfo } from 'node:net';
import { io, type Socket } from 'socket.io-client';
import { ImportQuestionBundle } from '../../src/modules/question-bank/application/import-question-bundle';
import { QuestionBankFacade } from '../../src/modules/question-bank/application/question-bank.facade';
import { QuestionBankCliModule } from '../../src/modules/question-bank/question-bank-cli.module';
import { CoreModule } from '../../src/shared/infrastructure/core.module';
import { writeBattleConfigFile } from '../support/battle-config';
import { bundle, forgedFixture } from '../support/question-bundles';
import { devSignIn } from '../support/sign-in';
import { createApiTestApp, testConfig } from '../support/test-app';

interface ServerEvent {
  type: string;
  battleId?: string;
  data: Record<string, unknown>;
}

interface Ack {
  accepted: boolean;
  code?: string;
  data?: Record<string, unknown>;
}

interface CardView {
  title: string;
  lineups: Record<'home' | 'away', { starters: { slotId: string; player: { name: string }; captain: boolean }[] }>;
}

describe('FORGED against the bot (e2e, 08 §26)', () => {
  let app: NestExpressApplication;
  let url: string;
  const sockets: Socket[] = [];
  const fixture = forgedFixture();

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(testConfig()), QuestionBankCliModule],
    }).compile();
    await moduleRef.init();
    const version = `forged-e2e-${randomUUID()}`;
    await moduleRef
      .get(ImportQuestionBundle)
      .importBundle(bundle(version, [fixture.line(`test:${randomUUID()}`)], fixture.entities));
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
      cfg.matchmaking['botFallbackAfterMs'] = 100;
      for (const profile of Object.values(cfg.bots.profiles)) profile['typingDelayMs'] = { min: 300, max: 400 };
      Object.assign(cfg.gameTypes['FORGED'] ?? {}, { roundCount: 1, forgeMs: 8_000, investigateMs: 8_000 });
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
    const send = (event: string, payload: Record<string, unknown>) =>
      socket.emitWithAck(event, { clientMsgId: randomUUID(), ...payload }) as Promise<Ack>;
    const waitFor = async (type: string, ms = 12_000) => {
      const deadline = Date.now() + ms;
      for (;;) {
        const found = events.find((e) => e.type === type);
        if (found) return found;
        if (Date.now() > deadline) throw new Error(`No ${type}; got ${events.map((e) => e.type).join(', ')}`);
        await new Promise((r) => setTimeout(r, 15));
      }
    };
    return { socket, events, send, waitFor };
  };

  it('forges, checks and scores one round, and tells the investigator nothing before the reveal', async () => {
    const player = await connectPlayer();
    await player.send('matchmaking:join', { gameType: 'FORGED' });
    const found = await player.waitFor('battle:found');
    const battleId = found.battleId as string;
    const me = found.data['youParticipantId'] as string;
    await player.send('battle:ready', { battleId });

    const start = await player.waitFor('round:start');
    expect(start.data).toMatchObject({
      gameType: 'FORGED',
      toolsLeft: { cleanBluff: 1, lens: 1 },
      pointValues: { foundAndNamed: 3, foundOnly: 1, fooled: 2, cleanCalled: 3 },
    });
    const roundNo = start.data['roundNo'] as number;
    const forgeEvent = await player.waitFor('forged:forge');
    const forgeCard = forgeEvent.data['card'] as CardView;
    // The card is found by a player on it, not by its title: the title comes in the player's
    // language, and the runner hands out the two cards in a random order.
    const truth = fixture.cards.find(
      (card) => card.away.starters[1]?.names.en === forgeCard.lineups.away.starters[1]?.player.name,
    );
    if (!truth) throw new Error('a card');
    expect(forgeEvent.data['forgeableSlotIds']).not.toContain('H0');
    // The score is a slot; the assister is never shown nor forged (08 §26.2).
    expect(forgeEvent.data['forgeableSlotIds']).toEqual(expect.arrayContaining(['SC', 'G1S', 'H3', 'HC', 'AC']));
    expect(forgeEvent.data['forgeableSlotIds']).not.toContain('G1A');

    const forge = (slotId: string, text: string) =>
      player.send('forged:forge', { battleId, roundNo, slotId, lie: { text } });
    expect(await player.send('forged:lens', { battleId, roundNo })).toMatchObject({
      accepted: false,
      code: 'NOT_INVESTIGATING',
    });
    expect(await forge('H0', truth.home.bench[0]?.names.en ?? '')).toMatchObject({
      accepted: false,
      code: 'CAPTAIN_CANNOT_BE_SWAPPED',
    });
    expect(await forge('H3', truth.away.bench[0]?.names.en ?? '')).toMatchObject({
      accepted: false,
      code: 'LIE_NOT_IN_MATCH',
    });
    const realScore = (forgeEvent.data['card'] as { score: { home: number; away: number } }).score;
    expect(
      await player.send('forged:forge', {
        battleId,
        roundNo,
        slotId: 'SC',
        lie: { score: { home: realScore.home, away: realScore.away } },
      }),
    ).toMatchObject({ accepted: false, code: 'LIE_IS_THE_TRUTH' });
    const lie = truth.home.bench[1]?.names.en ?? '';
    expect(await forge('H3', lie)).toMatchObject({
      accepted: true,
      data: { slotId: 'H3', part: 'LINEUP', lie: { name: lie } },
    });

    const investigate = await player.waitFor('forged:investigate');
    expect(investigate.data['card']).toBeDefined();
    const lens = await player.send('forged:lens', { battleId, roundNo });
    expect(lens).toMatchObject({ accepted: true });
    expect(['GOALS', 'LINEUP', 'CAPTAIN', 'CLEAN']).toContain(lens.data?.['part']);
    expect(await player.send('forged:lens', { battleId, roundNo })).toMatchObject({
      accepted: false,
      code: 'NO_TOOL_LEFT',
    });
    expect(await player.send('forged:accuse', { battleId, roundNo, slotId: 'Z9', truth: { text: 'x' } })).toMatchObject(
      {
        accepted: false,
      },
    );
    expect(await player.send('forged:clean', { battleId, roundNo })).toMatchObject({ accepted: true });
    expect(await player.send('forged:clean', { battleId, roundNo })).toMatchObject({
      accepted: false,
      code: 'ALREADY_ANSWERED',
    });

    const result = await player.waitFor('round:result');
    // Nothing before the reveal tells the investigator what was forged (08 §26.5 hidden information).
    const before = player.events.slice(0, player.events.indexOf(result));
    for (const event of before) {
      expect(JSON.stringify(event.data)).not.toMatch(/"forged"|"outcome"|"truth"/);
    }
    for (const progress of before.filter((event) => event.type === 'forged:progress')) {
      expect(Object.keys(progress.data).sort()).toEqual(['doneParticipantIds', 'phase', 'roundNo']);
    }

    const reveal = result.data['reveal'] as { cards: Record<string, unknown>[] };
    expect(reveal.cards).toHaveLength(2);
    const mine = reveal.cards.find((card) => card['forgerId'] === me);
    expect(mine).toMatchObject({
      forged: { slotId: 'H3', part: 'LINEUP', lie: { name: lie }, truth: { name: truth.home.starters[3]?.names.en } },
    });
    const myCheck = reveal.cards.find((card) => card['investigatorId'] === me);
    expect(myCheck).toMatchObject({ verdict: { kind: 'CLEAN' } });
    expect(['FOOLED', 'CLEAN_CALLED']).toContain(myCheck?.['outcome']);
    await player.waitFor('battle:completed');
  }, 40_000);
});
