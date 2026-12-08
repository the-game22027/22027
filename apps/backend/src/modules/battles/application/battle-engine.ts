import {
  type BeforeApplicationShutdown,
  Inject,
  Injectable,
  Logger,
  type OnApplicationBootstrap,
} from '@nestjs/common';
import { randomInt } from 'node:crypto';
import {
  AnswerCatalogQuery,
  AnswerChecker,
  ContentSelector,
  type GameType,
  LinkGraphQuery,
  PlayerFactsQuery,
  RoundContentQuery,
} from '@modules/question-bank';
import { ScoringRuleSets } from '@modules/points';
import { UsersFacade } from '@modules/users';
import { CLOCK, type Clock, ID_GENERATOR, type IdGenerator, type Locale } from '@shared/kernel';
import { type BattlePointsRuleSet, selectRuleForBattleMode } from '../domain/leaderboard-points';
import type { RockPaperScissorsChoice } from '../domain/first-mover/rock-paper-scissors-duel';
import { SeededRandom } from '../domain/random-source';
import { shufflePoolForDraw } from '../domain/segments';
import { parseBattlePointsRuleSet } from './battle-points-rule-set';
import {
  BATTLE_SETTINGS,
  type BattleConfigSnapshot,
  type BattleSegmentSnapshot,
  type BattleSettings,
  findGameSettings,
  findSegmentRoundCount,
} from './battle-settings';
import { type Ack, LiveBattle, type LiveParticipant } from './live-battle';
import { pickContentSkippingSeen } from './pick-content-skipping-seen';
import { ACTIVITY_GUARD, type Activity, type ActivityGuard } from './ports/activity-guard';
import { BATTLE_NOTIFIER, type BattleNotifier } from './ports/battle-notifier';
import { BATTLE_REPOSITORY, type BattleRepository } from './ports/battle-repository';
import { TIMER_SCHEDULER, type TimerScheduler } from './ports/timer-scheduler';
import type { ForgedScore, PlayerAnswer, PlayerCommand } from './rounds/round-runner';

export class NoPlayableContentError extends Error {
  /** `gameType` null: no game of the random pool had content left (08 §19.3). */
  constructor(gameType: GameType | null, locales: Locale[]) {
    super(`No published ${gameType ?? 'random pool'} content in ${locales.join(' and ')}`);
  }
}

const battleActivity = (battleId: string): Activity => `BATTLE:${battleId}`;

/**
 * Owns the battles this API process is running (03 §4): creates them, routes player commands to them,
 * and frees players when they end. Single instance for now; several instances need battle ownership (P6.3+).
 */
@Injectable()
export class BattleEngine implements OnApplicationBootstrap, BeforeApplicationShutdown {
  private readonly logger = new Logger(BattleEngine.name);
  private readonly live = new Map<string, LiveBattle>();
  /** Which live battle each human is in, for disconnects and reconnects. */
  private readonly battleOfUser = new Map<string, string>();
  private shuttingDown = false;
  /** Parsed BATTLE rule sets by id: a rule set never changes once stored. */
  private readonly pointsRuleSets = new Map<string, BattlePointsRuleSet>();
  private readonly roomBattleListeners: ((roomId: string, battleId: string) => Promise<void>)[] = [];

  constructor(
    @Inject(BATTLE_REPOSITORY) private readonly battles: BattleRepository,
    @Inject(ACTIVITY_GUARD) private readonly activities: ActivityGuard,
    @Inject(BATTLE_NOTIFIER) private readonly notifier: BattleNotifier,
    @Inject(TIMER_SCHEDULER) private readonly timers: TimerScheduler,
    @Inject(BATTLE_SETTINGS) private readonly settings: BattleSettings,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    private readonly selector: ContentSelector,
    private readonly rounds: RoundContentQuery,
    private readonly checker: AnswerChecker,
    private readonly catalog: AnswerCatalogQuery,
    private readonly linkGraph: LinkGraphQuery,
    private readonly playerFacts: PlayerFactsQuery,
    private readonly users: UsersFacade,
    private readonly scoringRuleSets: ScoringRuleSets,
  ) {}

  /**
   * In the background: the API must start (and report "not ready") even while Postgres or Redis is down,
   * so the boot never waits for this cleanup.
   */
  onApplicationBootstrap(): void {
    this.abandonBattlesLeftByPreviousProcess().catch((error: unknown) => {
      this.logger.error(
        `Could not abandon unfinished battles: ${error instanceof Error ? error.message : String(error)}`,
      );
    });
  }

  /** Nothing runs the battles a previous process left unfinished (WEBSOCKET.md §6.5): close them, free their players. */
  private async abandonBattlesLeftByPreviousProcess(): Promise<void> {
    const { battleIds, userIds } = await this.battles.abandonUnfinishedBattles(this.clock.now());
    for (const userId of userIds) {
      const activity = await this.activities.findActivity(userId);
      if (activity && battleIds.some((battleId) => activity === battleActivity(battleId))) {
        await this.activities.releaseActivity(userId, activity);
      }
    }
    if (battleIds.length > 0)
      this.logger.warn(`Abandoned ${String(battleIds.length)} battles left by a previous process`);
  }

  /** Before, not on, shutdown: the database connection closes in the later hook, after this work is done. */
  async beforeApplicationShutdown(): Promise<void> {
    // From here on, sockets dropping and late commands find no battle, so nothing new reaches the database.
    this.shuttingDown = true;
    const battles = [...this.live.values()];
    this.live.clear();
    this.battleOfUser.clear();
    await Promise.all(battles.map((battle) => battle.stopAndFinishQueuedWork()));
  }

  /**
   * A matchmaking battle (03 §3.3): two queued players, or one queued player and a bot (DEC-39). Moves
   * every player from their queue ticket to the battle. `gameType` null: the random match, segments drawn
   * from the pool (08 §19.3). Throws NoPlayableContentError when the bank has nothing playable in all the
   * players' languages.
   */
  async createMatchmakingBattle(
    gameType: GameType | null,
    players: { userId: string; queueActivity: Activity }[],
    withBot: boolean,
  ): Promise<string> {
    const battleId = this.ids.next();
    await this.openBattle({
      battleId,
      mode: 'MATCHMAKING',
      roomId: null,
      segments: gameType ? [{ gameType, roundCount: null }] : 'DRAW_FROM_POOL',
      userIds: players.map((player) => player.userId),
      withBot,
      difficulties: null,
      // DEC-65: random matches play every topic.
      topics: [],
      moveActivities: async () => {
        const moved: string[] = [];
        for (const { userId, queueActivity } of players) {
          if (await this.activities.replaceActivity(userId, queueActivity, battleActivity(battleId))) {
            moved.push(userId);
          }
        }
        return moved;
      },
    });
    return battleId;
  }

  /**
   * A room battle (03 §3.4 step 6): every present member, never a bot (03 §3.5). Members keep their ROOM
   * activity while they play. `difficulties` is the host's level (ADR-0020), null for any; `topics` the host's topics
   * (08 §8.1), empty for General.
   */
  async createRoomBattle(battle: {
    battleId: string;
    roomId: string;
    hostUserId?: string;
    /** The host's games in order; a null `roundCount` is the game's official count (08 §19.4). */
    segments: { gameType: GameType; roundCount: number | null }[];
    userIds: string[];
    difficulties: number[] | null;
    topics: string[];
  }): Promise<void> {
    await this.openBattle({
      ...battle,
      hostUserId: battle.hostUserId ?? battle.userIds[0] ?? null,
      mode: 'ROOM',
      withBot: false,
      moveActivities: null,
    });
  }

  /** Called with the room and battle when a room battle ends for any reason (the room goes back to its lobby). */
  whenRoomBattleEnds(listener: (roomId: string, battleId: string) => Promise<void>): void {
    this.roomBattleListeners.push(listener);
  }

  private async openBattle(request: {
    battleId: string;
    mode: 'MATCHMAKING' | 'ROOM';
    roomId: string | null;
    hostUserId?: string | null;
    /**
     * In order; a null `roundCount` is the game's official count for this many players (08 §19.4).
     * DRAW_FROM_POOL: the random match's segments, drawn with the battle's seed (08 §19.3).
     */
    segments: { gameType: GameType; roundCount: number | null }[] | 'DRAW_FROM_POOL';
    userIds: string[];
    withBot: boolean;
    difficulties: number[] | null;
    /** Any of these topics; empty = no topic filter. */
    topics: string[];
    /** Matchmaking: moves each player to the battle, returning those it moved; null keeps activities as they are. */
    moveActivities: (() => Promise<string[]>) | null;
  }): Promise<void> {
    const { battleId, mode, roomId, withBot } = request;
    if (this.shuttingDown) throw new Error('The API is shutting down');
    const accounts = await Promise.all(
      request.userIds.map(async (userId) => {
        const account = await this.users.getAccount(userId);
        if (!account) throw new Error(`User ${userId} not found`);
        return account;
      }),
    );
    const locales = [...new Set(accounts.map((account) => account.locale))];
    const seed = randomInt(2 ** 31);
    const random = new SeededRandom(seed);
    const questionIds: string[] = [];
    const segments: BattleSegmentSnapshot[] = [];
    const drawing = request.segments === 'DRAW_FROM_POOL';
    const plans: { gameType: GameType; roundCount: number | null }[] =
      request.segments === 'DRAW_FROM_POOL'
        ? shufflePoolForDraw(
            this.settings.matchmaking.segments.pool.filter(
              ({ gameType }) => findGameSettings(this.settings, gameType)?.enabled === true,
            ),
            random,
          )
        : request.segments;
    for (const plan of plans) {
      if (drawing && segments.length === this.settings.matchmaking.segments.count) break;
      const game = findGameSettings(this.settings, plan.gameType);
      if (!game) throw new Error(`${plan.gameType} has no battle config`);
      let picked: string[];
      try {
        picked = await this.pickContent(
          accounts.map((account) => account.id),
          plan.gameType,
          locales,
          findSegmentRoundCount(game, request.userIds.length, plan.roundCount),
          { difficulties: request.difficulties, topics: request.topics },
          questionIds,
        );
      } catch (error) {
        // A drawn game with nothing left for these players gives way to the next one in the draw.
        if (drawing && error instanceof NoPlayableContentError) continue;
        throw error;
      }
      questionIds.push(...picked);
      segments.push({ segmentNo: segments.length + 1, gameType: plan.gameType, roundCount: picked.length, game });
    }
    if (segments.length === 0) throw new NoPlayableContentError(null, locales);
    const profileKeys = Object.keys(this.settings.bots.profiles).sort();
    const botProfileKey = withBot ? profileKeys[Math.floor(random.next() * profileKeys.length)] : null;
    const now = this.clock.now();
    const readyDeadlineAt = new Date(now.getTime() + this.settings.engine.readyTimeoutMs);
    const config: BattleConfigSnapshot = {
      segments,
      engine: this.settings.engine,
      pointsPerPlayerBeaten: this.settings.segments.pointsPerPlayerBeaten,
      answers: this.settings.answers,
      botProfile: botProfileKey,
      seed,
      leaderboardPoints: await this.findLeaderboardPointsOfBattle(mode, botProfileKey !== null),
      ...(mode === 'ROOM' ? { roomFilters: { topics: request.topics, difficulties: request.difficulties } } : {}),
    };

    const participants: LiveParticipant[] = accounts.map((account, seat) => ({
      id: this.ids.next(),
      kind: 'HUMAN',
      userId: account.id,
      locale: account.locale,
      seat,
      user: {
        id: account.id,
        displayName: account.displayName,
        username: account.username,
        avatarUrl: account.avatarUrl,
      },
      bot: null,
      ready: false,
      activeSocketId: null,
      connected: true,
      forfeited: false,
    }));
    if (botProfileKey) {
      participants.push({
        id: this.ids.next(),
        kind: 'BOT',
        userId: null,
        locale: accounts[0].locale,
        seat: participants.length,
        user: null,
        bot: { profileKey: botProfileKey, profile: this.settings.bots.profiles[botProfileKey] },
        ready: true,
        activeSocketId: null,
        connected: true,
        forfeited: false,
      });
    }

    await this.battles.createBattle({
      id: battleId,
      mode,
      roomId,
      // A battle of several games has no single game type (08 §19.5).
      gameType: segments.length === 1 ? segments[0].gameType : null,
      hasBot: botProfileKey !== null,
      config,
      ruleSetId: config.leaderboardPoints?.ruleSetId ?? null,
      createdAt: now,
      readyDeadlineAt,
      questionIds,
      participants: participants.map((participant) => ({
        id: participant.id,
        kind: participant.kind,
        userId: participant.userId,
        botProfile: participant.bot?.profileKey ?? null,
        botDisplay: participant.bot?.profile.displayNames ?? null,
        locale: participant.locale,
        seat: participant.seat,
        readyAt: participant.kind === 'BOT' ? now : null,
      })),
    });
    const moved = request.moveActivities ? await request.moveActivities() : request.userIds;
    if (moved.length < request.userIds.length) {
      // A player's ticket was no longer theirs (they left at the same moment): nobody plays this battle.
      await this.battles.cancelBattle(battleId, this.clock.now(), 'CANCELLED');
      for (const userId of moved) await this.activities.releaseActivity(userId, battleActivity(battleId));
      throw new Error(`A player left the queue before battle ${battleId} started`);
    }

    const battle = new LiveBattle(
      battleId,
      mode,
      roomId,
      participants,
      questionIds,
      config,
      readyDeadlineAt,
      {
        repository: this.battles,
        notifier: this.notifier,
        timers: this.timers,
        clock: this.clock,
        rounds: this.rounds,
        checker: this.checker,
        catalog: this.catalog,
        linkGraph: this.linkGraph,
        playerFacts: this.playerFacts,
        logger: this.logger,
        random,
        onFinished: (finished) => this.forgetBattle(finished),
      },
      request.hostUserId ?? null,
    );
    this.live.set(battleId, battle);
    for (const userId of request.userIds) this.battleOfUser.set(userId, battleId);
    await battle.open();
  }

  /** The active BATTLE rule set's section for this mode (08 §6.1); null when none is active. */
  private async findLeaderboardPointsOfBattle(
    mode: 'MATCHMAKING' | 'ROOM',
    hasBot: boolean,
  ): Promise<BattleConfigSnapshot['leaderboardPoints']> {
    const active = await this.scoringRuleSets.findActiveRuleSet('BATTLE');
    if (!active) {
      this.logger.warn('No active BATTLE rule set: this battle earns no leaderboard points (08 §6.1)');
      return null;
    }
    let ruleSet = this.pointsRuleSets.get(active.id);
    if (!ruleSet) {
      ruleSet = parseBattlePointsRuleSet(active.config);
      this.pointsRuleSets.set(active.id, ruleSet);
    }
    return { ruleSetId: active.id, rule: selectRuleForBattleMode(ruleSet, mode, hasBot) };
  }

  ready(battleId: string, userId: string, socketId: string, clientMsgId: string): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) => battle.ready(userId, socketId, clientMsgId));
  }

  buzz(battleId: string, userId: string, socketId: string, roundNo: number, clientMsgId: string): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) => battle.buzz(userId, socketId, roundNo, clientMsgId));
  }

  answer(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    answer: PlayerAnswer,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.answer(userId, socketId, roundNo, answer, clientMsgId),
    );
  }

  /** `battle:continue` («نكمل», 08 §2.5). */
  continueToNext(battleId: string, userId: string, socketId: string, clientMsgId: string): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) => battle.continueToNext(userId, socketId, clientMsgId));
  }

  pickRockPaperScissors(
    battleId: string,
    userId: string,
    socketId: string,
    attempt: number,
    choice: RockPaperScissorsChoice,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.pickRockPaperScissors(userId, socketId, attempt, choice, clientMsgId),
    );
  }

  claimGridCell(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    claim: { cell: number; text: string },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(
        userId,
        socketId,
        roundNo,
        { type: 'GRID_CLAIM', cell: claim.cell, answer: { text: claim.text } },
        clientMsgId,
      ),
    );
  }

  skipGridTurn(battleId: string, userId: string, socketId: string, roundNo: number, clientMsgId: string): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, { type: 'GRID_SKIP' }, clientMsgId),
    );
  }

  /** `mines:bury`, `mines:answer`, `mines:scan` (08 §10.3). */
  sendMinesCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command: Extract<PlayerCommand, { type: 'MINE_BURY' | 'MINE_ANSWER' | 'MINE_SCAN' }>,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `auction:pick`, `auction:bid`, `auction:call`, `auction:answer` (08 §11.3). */
  sendAuctionCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command: Extract<PlayerCommand, { type: 'AUCTION_PICK' | 'AUCTION_BID' | 'AUCTION_CALL' | 'AUCTION_ANSWER' }>,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `hex:pick`, `hex:answer` (08 §13.4). */
  sendHexCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command: Extract<PlayerCommand, { type: 'HEX_PICK' | 'HEX_ANSWER' }>,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `lineup:answer` (08 §14.3). */
  sendLineupAnswer(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    text: string,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, { type: 'LINEUP_ANSWER', answer: { text } }, clientMsgId),
    );
  }

  /** `oneTwo:pass` and `oneTwo:answer` (08 §15.3). */
  sendOneTwoCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command: { type: 'ONE_TWO_PASS'; passType: string } | { type: 'ONE_TWO_ANSWER'; answer: { text: string } },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `bridge:pick` and `bridge:answer` (08 §16.3). */
  sendBridgeCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command: { type: 'BRIDGE_PICK'; line: number } | { type: 'BRIDGE_ANSWER'; answer: { text: string } },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `press:stack`, `press:challenge`, `press:claim` and `press:prove` (08 §20.4, WEBSOCKET.md §3). */
  sendHighPressCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command:
      | { type: 'PRESS_STACK'; cardId: string }
      | { type: 'PRESS_CHALLENGE' }
      | { type: 'PRESS_CLAIM' }
      | { type: 'PRESS_PROVE'; answer: { text: string } },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `radar:hide`, `radar:guess` and `radar:scout` (08 §22.3, WEBSOCKET.md §3). */
  sendRadarCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command:
      | { type: 'RADAR_HIDE'; card: number }
      | { type: 'RADAR_GUESS'; answer: { text: string } }
      | { type: 'RADAR_SCOUT' },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `forged:forge`, `lens`, `accuse` and `clean` (08 §26, WEBSOCKET.md §3). */
  sendForgedCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command:
      | {
          type: 'FORGED_FORGE';
          slotId: string;
          clean: boolean;
          lie: { text: string } | ForgedScore | { entityId: string };
        }
      | { type: 'FORGED_LENS' }
      | { type: 'FORGED_ACCUSE'; slotId: string; truth: { text: string } | ForgedScore }
      | { type: 'FORGED_CLEAN' },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `exclusive:pick`, `write`, `clear`, `read` and `lock` (08 §23.3, WEBSOCKET.md §3). */
  sendExclusiveCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command:
      | { type: 'EXCLUSIVE_PICK'; list: number }
      | { type: 'EXCLUSIVE_WRITE'; slot: number; text: string }
      | { type: 'EXCLUSIVE_CLEAR'; slot: number }
      | { type: 'EXCLUSIVE_READ'; targetId: string; text: string }
      | { type: 'EXCLUSIVE_LOCK' },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `whoHolds:pick`, `show`, `guess` and `end` (08 §24, WEBSOCKET.md §3). */
  sendWhoHoldsCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command:
      | { type: 'WHO_HOLDS_PICK'; text: string }
      | { type: 'WHO_HOLDS_SHOW'; condition: number }
      | { type: 'WHO_HOLDS_GUESS'; targetId: string; cardNo: number; text: string }
      | { type: 'WHO_HOLDS_END' },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `siege:move` (08 §25.5, WEBSOCKET.md §3). */
  sendSiegeMove(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    cell: { row: number; col: number },
    text: string,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, { type: 'SIEGE_MOVE', cell, answer: { text } }, clientMsgId),
    );
  }

  /** `thread:answer` and `thread:jump` (08 §17.3). */
  sendThreadCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command: { type: 'THREAD_ANSWER'; room: number; answer: { text: string } } | { type: 'THREAD_JUMP'; room: number },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `imposter:clue`, `imposter:vote` and `imposter:guess` (08 §18.4). */
  sendImposterCommand(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    command:
      | { type: 'IMPOSTER_CLUE'; text: string }
      | { type: 'IMPOSTER_VOTE'; participantId: string }
      | { type: 'IMPOSTER_GUESS'; answer: { text: string } },
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, command, clientMsgId),
    );
  }

  /** `vault:try` (08 §12.3). */
  sendVaultTry(
    battleId: string,
    userId: string,
    socketId: string,
    roundNo: number,
    answers: number[],
    clientMsgId: string,
  ): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) =>
      battle.roundCommand(userId, socketId, roundNo, { type: 'VAULT_TRY', answers }, clientMsgId),
    );
  }

  forfeit(battleId: string, userId: string, clientMsgId: string): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) => battle.forfeit(userId, clientMsgId));
  }

  resync(battleId: string, userId: string, socketId: string, clientMsgId: string): Promise<Ack> {
    return this.withBattle(battleId, clientMsgId, (battle) => battle.resync(userId, socketId, clientMsgId));
  }

  /** The user's last socket dropped: their battle starts the reconnect grace (WEBSOCKET.md §6). */
  async userDisconnected(userId: string): Promise<void> {
    await this.liveBattleOf(userId)?.disconnect(userId);
  }

  /** A socket of the user connected again; the client then sends battle:resync for the snapshot. */
  async userConnected(userId: string): Promise<void> {
    await this.liveBattleOf(userId)?.reconnect(userId);
  }

  /** The battle a user is playing right now, for play-state. */
  findLiveBattleIdOfUser(userId: string): { battleId: string; status: string } | null {
    const battle = this.liveBattleOf(userId);
    return battle ? { battleId: battle.id, status: battle.status } : null;
  }

  private liveBattleOf(userId: string): LiveBattle | undefined {
    const battleId = this.battleOfUser.get(userId);
    return battleId ? this.live.get(battleId) : undefined;
  }

  private withBattle(battleId: string, clientMsgId: string, run: (battle: LiveBattle) => Promise<Ack>): Promise<Ack> {
    const battle = this.live.get(battleId);
    // A finished or unknown battle looks the same to the caller: they are not playing in it.
    if (!battle) return Promise.resolve({ clientMsgId, accepted: false, code: 'NOT_PARTICIPANT' });
    return run(battle);
  }

  /** DEC-44: what none of the players has seen; seen questions only when the bank is short. */
  private async pickContent(
    userIds: string[],
    gameType: GameType,
    locales: Locale[],
    roundCount: number,
    room: { difficulties: number[] | null; topics: string[] },
    pickedAlready: readonly string[],
  ): Promise<string[]> {
    const game = findGameSettings(this.settings, gameType);
    // A room's level (ADR-0020) replaces the game type's own selection, unless the game type keeps its own.
    // Topics always apply: an IMPOSTER room on la-liga plays La Liga players (08 §8.1).
    const levelDifficulties = game?.selection.followsRoomLevel === false ? null : room.difficulties;
    const difficulties = levelDifficulties ?? game?.selection.difficulties ?? null;
    const filter = {
      gameType: game?.contentGameType ?? gameType,
      count: roundCount,
      locales,
      ...(difficulties ? { difficulties } : {}),
      ...(room.topics.length > 0 ? { topics: room.topics } : {}),
      // A grid is picked only when every cell has enough valid players (08 §6).
      ...(game && 'minAnswersPerCell' in game ? { minAnswersPerSlot: game.minAnswersPerCell } : {}),
    };
    const seen = await this.battles.findSeenQuestionIdsMostRecentFirst(userIds);
    const { contentIds, repeatedCount } = await pickContentSkippingSeen(this.selector, filter, seen, pickedAlready);
    if (contentIds.length === 0) throw new NoPlayableContentError(gameType, locales);
    if (repeatedCount > 0) {
      this.logger.warn(
        `Seen questions repeated for ${gameType}: ${String(repeatedCount)}/${String(roundCount)} rounds`,
      );
    }
    return contentIds;
  }

  private async forgetBattle(battle: LiveBattle): Promise<void> {
    this.live.delete(battle.id);
    for (const userId of battle.humanUserIds) {
      if (this.battleOfUser.get(userId) === battle.id) this.battleOfUser.delete(userId);
    }
    for (const userId of battle.humanUserIds) await this.activities.releaseActivity(userId, battleActivity(battle.id));
    if (battle.roomId) {
      for (const listener of this.roomBattleListeners) {
        await listener(battle.roomId, battle.id).catch((error: unknown) => {
          this.logger.error(`Room ${battle.roomId ?? ''} did not return to its lobby: ${String(error)}`);
        });
      }
    }
  }
}
