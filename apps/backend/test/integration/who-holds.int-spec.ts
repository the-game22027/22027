import { Test, type TestingModule } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import { BattleEngine } from '../../src/modules/battles/application/battle-engine';
import { BATTLE_NOTIFIER, type BattleNotifier } from '../../src/modules/battles/application/ports/battle-notifier';
import { BattlesModule } from '../../src/modules/battles/battles.module';
import { ImportQuestionBundle } from '../../src/modules/question-bank/application/import-question-bundle';
import { QuestionBankFacade } from '../../src/modules/question-bank/application/question-bank.facade';
import { QuestionBankCliModule } from '../../src/modules/question-bank/question-bank-cli.module';
import { CoreModule } from '../../src/shared/infrastructure/core.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { UuidV7Generator } from '../../src/shared/kernel';
import { writeBattleConfigFile } from '../support/battle-config';
import { bundle, whoHoldsFixture } from '../support/question-bundles';
import { testConfig } from '../support/test-app';

interface EmittedEvent {
  userId: string;
  type: string;
  payload: { battleId?: string; seq?: number; type: string; data: Record<string, unknown> };
}

class MemoryNotifier implements BattleNotifier {
  readonly events: EmittedEvent[] = [];
  sendToUser(userId: string, event: string, payload: unknown): void {
    this.events.push({
      userId,
      type: event,
      payload: payload as EmittedEvent['payload'],
    });
  }
  isUserConnected(): Promise<boolean> {
    return Promise.resolve(true);
  }
  waitFor(userId: string, type: string, match: (data: Record<string, unknown>) => boolean = () => true, ms = 5_000) {
    const deadline = Date.now() + ms;
    return new Promise<EmittedEvent>((resolve, reject) => {
      const check = () => {
        const found = this.events.find((e) => e.userId === userId && e.type === type && match(e.payload.data));
        if (found) return resolve(found);
        if (Date.now() > deadline) return reject(new Error(`Timed out waiting for ${type} for ${userId}`));
        setTimeout(check, 15);
      };
      check();
    });
  }
}

describe('WHO_HOLDS runner timers and concurrency (integration)', () => {
  let moduleRef: TestingModule;
  let prisma: PrismaService;
  let engine: BattleEngine;
  let notifier: MemoryNotifier;
  const ids = new UuidV7Generator();
  const fixture = whoHoldsFixture();

  const createUser = async () => {
    const id = ids.next();
    await prisma.user.create({
      data: {
        id,
        profile: { create: { displayName: `User ${id.slice(0, 6)}`, locale: 'en' } },
      },
    });
    return id;
  };

  beforeAll(async () => {
    const configPath = writeBattleConfigFile((json) => {
      const cfg = json as {
        engine: Record<string, number>;
        gameTypes: Record<string, Record<string, unknown>>;
      };
      cfg.engine = {
        readyTimeoutMs: 5_000,
        latencyGraceMs: 30,
        betweenRoundsMs: 50,
        betweenSegmentsMs: 50,
        reconnectGraceMs: 500,
      };
      Object.assign(cfg.gameTypes['WHO_HOLDS'] ?? {}, {
        pickMs: 400,
        chooseMs: 250,
        repickMs: 300,
        flipMs: 2_000,
        survivalGraceMs: 2_000,
        wrongLockMs: 500,
        maxMatchMs: 60_000,
      });
    });

    const appConfig = testConfig({ BATTLE_CONFIG_PATH: configPath });
    notifier = new MemoryNotifier();
    moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(appConfig), QuestionBankCliModule, BattlesModule.register(appConfig)],
    })
      .overrideProvider(BATTLE_NOTIFIER)
      .useValue(notifier)
      .compile();
    await moduleRef.init();
    prisma = moduleRef.get(PrismaService);
    engine = moduleRef.get(BattleEngine, { strict: false });

    const version = `whoholds-int-${randomUUID()}`;
    await moduleRef.get(ImportQuestionBundle).importBundle(
      bundle(version, [fixture.line(`test:${randomUUID()}`)], fixture.entities, undefined, {
        cards: fixture.cards,
        facts: fixture.facts,
      }),
    );
    await moduleRef.get(QuestionBankFacade).publishQuestionsOfBundle(version);
  });

  afterAll(async () => {
    await moduleRef.close();
  });

  async function openReadyBattle() {
    const users = [await createUser(), await createUser(), await createUser()];
    const battleId = ids.next();
    const roomId = ids.next();
    await prisma.battleRoom.create({
      data: {
        id: roomId,
        code: `T${randomUUID().slice(0, 5).toUpperCase()}`,
        hostUserId: users[0],
        gameType: 'WHO_HOLDS',
        config: { maxPlayers: 8, difficultyLevel: 'MIXED', topics: [] },
        createdAt: new Date(),
        lastActivityAt: new Date(),
        expiresAt: new Date(Date.now() + 60_000),
      },
    });
    await engine.createRoomBattle({
      battleId,
      roomId,
      hostUserId: users[0],
      segments: [{ gameType: 'WHO_HOLDS', roundCount: 1 }],
      userIds: users,
      difficulties: null,
      topics: [],
    });
    const found = await notifier.waitFor(users[0], 'battle:found');
    const players = found.payload.data['players'] as { participantId: string; user: { id: string } }[];
    const participantOf = (userId: string) => players.find((p) => p.user.id === userId)!.participantId;
    for (const userId of users) {
      await engine.ready(battleId, userId, `sock-${userId}`, ids.next());
    }
    await notifier.waitFor(users[0], 'round:start');
    return { battleId, users, participantOf };
  }

  it('auto-picks at pickDeadlineAt, auto-shows at choose timeout, auto-repicks at repick timeout, and serializes simultaneous right guesses', async () => {
    const { battleId, users, participantOf } = await openReadyBattle();
    const [u1, u2, u3] = users;

    // Wait for pickDeadlineAt (400ms + 30ms grace): server auto-picks all 3 seats and starts PLAYING!
    await notifier.waitFor(u1, 'whoHolds:started', () => true, 3_000);
    const u1CardEvent = notifier.events.find(
      (e) => e.userId === u1 && e.type === 'whoHolds:card' && e.payload.data['participantId'] === participantOf(u1),
    )!;
    expect(u1CardEvent.payload.data['auto']).toBe(true);
    const u1CardNo = u1CardEvent.payload.data['cardNo'] as number;
    const u1EntityName = (u1CardEvent.payload.data['entity'] as { name: string }).name;

    // Fire two simultaneous right guesses from u2 and u3 on u1's card!
    const [ack2, ack3] = await Promise.all([
      engine.sendWhoHoldsCommand(
        battleId,
        u2,
        `sock-${u2}`,
        1,
        { type: 'WHO_HOLDS_GUESS', targetId: participantOf(u1), cardNo: u1CardNo, text: u1EntityName },
        ids.next(),
      ),
      engine.sendWhoHoldsCommand(
        battleId,
        u3,
        `sock-${u3}`,
        1,
        { type: 'WHO_HOLDS_GUESS', targetId: participantOf(u1), cardNo: u1CardNo, text: u1EntityName },
        ids.next(),
      ),
    ]);

    const acceptedResults = [ack2, ack3].filter((a) => a.accepted);
    const rejectedResults = [ack2, ack3].filter((a) => !a.accepted);
    expect(acceptedResults).toHaveLength(1);
    expect(acceptedResults[0].data).toMatchObject({ result: 'RIGHT' });
    expect(rejectedResults).toHaveLength(1);
    expect(rejectedResults[0].code).toBe('CARD_CHANGED');

    // u1 is now re-picking; let repickMs (300ms) time out -> server places a new card for u1!
    const repickedCard = await notifier.waitFor(
      u1,
      'whoHolds:card',
      (data) => data['participantId'] === participantOf(u1) && (data['cardNo'] as number) > u1CardNo,
      3_000,
    );
    expect(repickedCard.payload.data['auto']).toBe(true);

    // End the battle cleanly as host u1
    const endAck = await engine.sendWhoHoldsCommand(
      battleId,
      u1,
      `sock-${u1}`,
      1,
      { type: 'WHO_HOLDS_END' },
      ids.next(),
    );
    expect(endAck.accepted).toBe(true);
    await notifier.waitFor(u1, 'battle:completed', () => true, 3_000);
  });

  it('auto-shows broader condition when chooseMs expires after a human pick', async () => {
    const { battleId, users, participantOf } = await openReadyBattle();
    const [u1] = users;
    const condEvent = await notifier.waitFor(u1, 'whoHolds:conditions');
    const conds = condEvent.payload.data['conditions'] as { id: string }[];
    const broader = condEvent.payload.data['broader'] as 0 | 1;

    // Pick a fitting player for u1, then do NOT call whoHolds:show
    const fitting = fixture.players.find((player, index) => {
      const fact = fixture.facts[index];
      return conds.every((c) => {
        if (c.id === 'honour:ballon-dor') return fact.profile.ballonDor >= 1;
        if (c.id === 'honour:ucl-winner') return (fact.profile.uclTitles ?? 0) >= 1;
        if (c.id === 'honour:world-cup-champion') return fact.profile.worldCupStatus === 'CHAMPION';
        return fact.cards.includes(c.id);
      });
    })!;
    const pickAck = await engine.sendWhoHoldsCommand(
      battleId,
      u1,
      `sock-${u1}`,
      1,
      { type: 'WHO_HOLDS_PICK', text: fitting.names.en },
      ids.next(),
    );
    expect(pickAck.accepted).toBe(true);

    // Wait for chooseMs (250ms) timeout -> u1 becomes READY, then match starts and u1's card has broader shown with auto: true
    await notifier.waitFor(u1, 'whoHolds:started', () => true, 3_000);
    const u1Card = notifier.events.find(
      (e) => e.userId === u1 && e.type === 'whoHolds:card' && e.payload.data['participantId'] === participantOf(u1),
    )!;
    expect(u1Card.payload.data['auto']).toBe(true);
    expect((u1Card.payload.data['shown'] as { id: string }).id).toBe(conds[broader].id);

    await engine.sendWhoHoldsCommand(battleId, u1, `sock-${u1}`, 1, { type: 'WHO_HOLDS_END' }, ids.next());
    await notifier.waitFor(u1, 'battle:completed', () => true, 3_000);
  });
});
