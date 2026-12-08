import type { Logger } from '@nestjs/common';
import type {
  AnswerCatalogQuery,
  AnswerChecker,
  LinkGraphQuery,
  PlayerFactsQuery,
  RoundContentQuery,
} from '@modules/question-bank';
import type { Clock } from '@shared/kernel';
import { chooseNextFirstMover, type FirstMoverOutcome } from '../domain/first-mover/next-first-mover';
import {
  addPick,
  closeAttempt,
  drawRandomChoice,
  findPickRejection,
  hasEveryonePicked,
  type RockPaperScissorsChoice,
  type RockPaperScissorsDuel,
  startRockPaperScissorsDuel,
} from '../domain/first-mover/rock-paper-scissors-duel';
import type { ParticipantId, RoundAction, RoundResult } from '../domain/games/game-rules';
import { calculateLeaderboardPoints } from '../domain/leaderboard-points';
import { type Placement, placeParticipantsByScore } from '../domain/placements';
import { type RandomSource, randomIntegerBetween } from '../domain/random-source';
import { placeParticipantsBySegments, scoreSegment, type SegmentResult } from '../domain/segments';
import type {
  AuctionGameSettings,
  VaultGameSettings,
  HexGameSettings,
  LineupGameSettings,
  OneTwoGameSettings,
  BridgeGameSettings,
  ThreadGameSettings,
  ImposterGameSettings,
  HighPressGameSettings,
  ForgedGameSettings,
  RadarGameSettings,
  ExclusiveGameSettings,
  WhoHoldsGameSettings,
  SiegeGameSettings,
  BattleConfigSnapshot,
  BattleSegmentSnapshot,
  GameSettings,
  GridGameSettings,
  MinesGameSettings,
  RevealGameSettings,
} from './battle-settings';
import type { LiveParticipant } from './live-participant';
import type { BattleNotifier } from './ports/battle-notifier';
import type { BattleRepository } from './ports/battle-repository';
import type { ScheduledTimer, TimerScheduler } from './ports/timer-scheduler';
import { GridRoundRunner } from './rounds/grid-round-runner';
import { AuctionRoundRunner } from './rounds/auction-round-runner';
import { VaultRoundRunner } from './rounds/vault-round-runner';
import { HexRoundRunner } from './rounds/hex-round-runner';
import { LineupRoundRunner } from './rounds/lineup-round-runner';
import { OneTwoRoundRunner } from './rounds/one-two-round-runner';
import { BridgeRoundRunner } from './rounds/bridge-round-runner';
import { ThreadRoundRunner } from './rounds/thread-round-runner';
import { ImposterRoundRunner } from './rounds/imposter-round-runner';
import { HighPressRoundRunner } from './rounds/high-press-round-runner';
import { ForgedRoundRunner } from './rounds/forged-round-runner';
import { RadarRoundRunner } from './rounds/radar-round-runner';
import { ExclusiveRoundRunner } from './rounds/exclusive-round-runner';
import { WhoHoldsRoundRunner } from './rounds/who-holds-round-runner';
import {
  type ContinueHold,
  findContinueReleaseAt,
  markReadyToContinue,
  openContinueHold,
} from '../domain/continue-hold';
import { SiegeRoundRunner } from './rounds/siege-round-runner';
import { MinesRoundRunner } from './rounds/mines-round-runner';
import { RevealRoundRunner } from './rounds/reveal-round-runner';
import type {
  PlayerAnswer,
  PlayerCommand,
  RoundCommandOutcome,
  RoundHost,
  RoundRunner,
  ViewerData,
} from './rounds/round-runner';

export type { LiveParticipant } from './live-participant';

export interface Ack {
  clientMsgId: string;
  accepted: boolean;
  code?: string;
  /** battle:resync only: what the player missed (WEBSOCKET.md §6). */
  snapshot?: Record<string, unknown>;
  /** A command whose result is private to the sender, such as `mines:bury` (08 §10.3). */
  data?: Record<string, unknown>;
}

type ForfeitReason = 'FORFEIT' | 'GRACE_EXPIRED' | 'NOT_READY';

export interface LiveBattleDependencies {
  repository: BattleRepository;
  notifier: BattleNotifier;
  timers: TimerScheduler;
  clock: Clock;
  rounds: RoundContentQuery;
  checker: AnswerChecker;
  catalog: AnswerCatalogQuery;
  linkGraph: LinkGraphQuery;
  playerFacts: PlayerFactsQuery;
  logger: Logger;
  random: RandomSource;
  /** Called once when the battle ends for any reason; the engine forgets it and frees its players. */
  onFinished: (battle: LiveBattle) => Promise<void>;
}

/**
 * One battle while it is played: the imperative shell around the pure rules (08 §2). Every command and
 * timer of this battle runs through one queue, one at a time, in arrival order, which is what makes
 * "first buzz wins" exact (learn/backend/one-at-a-time-per-game.md).
 */
export class LiveBattle {
  status: 'WAITING_READY' | 'PICKING_FIRST' | 'IN_PROGRESS' | 'FINISHED' = 'WAITING_READY';
  /** Per-participant monotonic event sequence, so owner-only events never cause `seq` gaps on other clients (ADR-0038). */
  private readonly seqByParticipant = new Map<ParticipantId, number>();
  /** Current room host participant id for room battles; null in matchmaking (ADR-0038). */
  private roomHostId: ParticipantId | null = null;
  /** Set at shutdown: no new timers. */
  private stopped = false;
  private queue: Promise<unknown> = Promise.resolve();
  private readonly timers = new Map<string, ScheduledTimer>();
  /** The pause between rounds or segments while players say «نكمل» (08 §2.5), with what runs after it. */
  private hold: { state: ContinueHold; next: () => Promise<void> } | null = null;
  private readonly acks = new Map<string, Ack>();
  /** Raw points over the whole battle, and in the current segment (08 §19). */
  private readonly scores = new Map<ParticipantId, number>();
  private readonly segmentScores = new Map<ParticipantId, number>();
  private readonly segmentResults: SegmentResult[][] = [];
  private segmentIndex = -1;
  private roundsPlayedInSegment = 0;
  /** Index in `questionIds` of the current round; a segment ended early by `targetScore` skips the rest of its own. */
  private roundIndex = -1;
  private runner: RoundRunner | null = null;
  private roundActionCount = 0;
  /** clientMsgId of the command being handled, so its recorded action keeps it (duplicate detection). */
  private handlingClientMsgId: string | null = null;
  /** Results of finished rounds, for snapshots. */
  private readonly roundResults: { roundNo: number; winnerParticipantIds: string[] }[] = [];
  /** Who moves first in the current or next round (08 §9.1); null for game types where everyone plays at once. */
  private firstMoverId: ParticipantId | null = null;
  private lastRoundWinnerId: ParticipantId | null = null;
  /** What the last round handed to the next one (08 §10.7); the battle never reads it. */
  private carryOver: unknown = undefined;
  /** The rock-paper-scissors duel while PICKING_FIRST, and the end of its current pick window. */
  private duel: RockPaperScissorsDuel | null = null;
  private duelPickDeadlineAt: Date | null = null;
  private readonly firstMoverOutcomes: FirstMoverOutcome[] = [];

  constructor(
    readonly id: string,
    readonly mode: 'MATCHMAKING' | 'ROOM',
    /** The room that plays this battle, for a room battle. */
    readonly roomId: string | null,
    readonly participants: LiveParticipant[],
    private readonly questionIds: string[],
    private readonly config: BattleConfigSnapshot,
    readonly readyDeadlineAt: Date,
    private readonly deps: LiveBattleDependencies,
    roomHostUserId: string | null = null,
  ) {
    for (const participant of participants) {
      this.scores.set(participant.id, 0);
      this.seqByParticipant.set(participant.id, 0);
    }
    if (roomHostUserId) {
      this.roomHostId = participants.find((participant) => participant.userId === roomHostUserId)?.id ?? null;
    }
  }

  get humanUserIds(): string[] {
    return this.participants.flatMap((participant) => (participant.userId ? [participant.userId] : []));
  }

  private get activeParticipants(): LiveParticipant[] {
    return this.participants.filter((participant) => !participant.forfeited);
  }

  /** The segment being played; the first one before the battle starts. */
  private get segment(): BattleSegmentSnapshot {
    return this.config.segments[Math.max(this.segmentIndex, 0)];
  }

  private get game(): GameSettings {
    return this.segment.game;
  }

  /** Where a segment's rounds start in `questionIds`: after every earlier segment's rounds. */
  private firstRoundIndexOf(segmentIndex: number): number {
    return this.config.segments.slice(0, segmentIndex).reduce((sum, segment) => sum + segment.roundCount, 0);
  }

  private nextRoundIndex(): number {
    return this.firstRoundIndexOf(this.segmentIndex) + this.roundsPlayedInSegment;
  }

  /** Announces the battle and starts the ready countdown. */
  open(): Promise<void> {
    return this.runInQueue(async () => {
      this.schedule('ready', this.readyDeadlineAt, () => this.onReadyDeadline());
      await this.emit('battle:found', (viewer) => ({
        // The first segment's game; `segments` lists them all (08 §19.5).
        gameType: this.segment.gameType,
        segments: this.segmentList(),
        mode: this.mode,
        ...(this.roomId ? { roomId: this.roomId } : {}),
        players: this.playersFor(viewer),
        youParticipantId: viewer.id,
        config: this.publicConfig(),
        readyDeadlineAt: this.readyDeadlineAt.toISOString(),
      }));
    });
  }

  ready(userId: string, socketId: string, clientMsgId: string): Promise<Ack> {
    return this.handleCommand(userId, clientMsgId, async (participant) => {
      if (this.status !== 'WAITING_READY' || participant.ready) return 'INVALID_STATE';
      participant.ready = true;
      participant.activeSocketId = socketId;
      await this.deps.repository.markParticipantReady(participant.id, this.deps.clock.now());
      if (this.activeParticipants.every((other) => other.ready)) await this.startBattle();
      return null;
    });
  }

  /** A round command (buzz, answer, grid claim, skip): checked here for what every game shares, then by the round. */
  roundCommand(
    userId: string,
    socketId: string,
    roundNo: number,
    command: PlayerCommand,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.handleCommand(userId, clientMsgId, async (participant) => {
      const problem = this.findRoundCommandProblem(participant, socketId, roundNo);
      if (problem) return problem;
      return this.runner ? this.runner.handleCommand(participant.id, command) : 'INVALID_STATE';
    });
  }

  /** `battle:rps-pick` (WEBSOCKET.md §3): one throw per attempt, kept secret until both are in. */
  pickRockPaperScissors(
    userId: string,
    socketId: string,
    attempt: number,
    choice: RockPaperScissorsChoice,
    clientMsgId: string,
  ): Promise<Ack> {
    return this.handleCommand(userId, clientMsgId, async (participant) => {
      if (this.status !== 'PICKING_FIRST' || !this.duel) return 'INVALID_STATE';
      if (participant.activeSocketId !== socketId) return 'NOT_ACTIVE_SOCKET';
      return this.takeRockPaperScissorsPick(participant.id, attempt, choice);
    });
  }

  buzz(userId: string, socketId: string, roundNo: number, clientMsgId: string): Promise<Ack> {
    return this.roundCommand(userId, socketId, roundNo, { type: 'BUZZ' }, clientMsgId);
  }

  answer(userId: string, socketId: string, roundNo: number, answer: PlayerAnswer, clientMsgId: string): Promise<Ack> {
    return this.roundCommand(userId, socketId, roundNo, { type: 'ANSWER', answer }, clientMsgId);
  }

  /** `battle:continue` («نكمل», 08 §2.5): ready for the next round or segment. */
  continueToNext(userId: string, socketId: string, clientMsgId: string): Promise<Ack> {
    return this.handleCommand(userId, clientMsgId, async (participant) => {
      const hold = this.hold;
      if (!hold) return 'INVALID_STATE';
      if (participant.activeSocketId !== socketId) return 'NOT_ACTIVE_SOCKET';
      if (hold.state.readyIds.includes(participant.id)) return null;
      hold.state = markReadyToContinue(hold.state, participant.id);
      await this.emitHold();
      this.releaseHoldIfEveryoneIsReady();
      return null;
    });
  }

  /** Leaving for good (WEBSOCKET.md §3 `battle:forfeit`): last placement, and the others play on or win. */
  forfeit(userId: string, clientMsgId: string): Promise<Ack> {
    return this.handleCommand(userId, clientMsgId, async (participant) => {
      if (this.status === 'FINISHED' || participant.forfeited) return 'INVALID_STATE';
      await this.forfeitParticipant(participant, 'FORFEIT');
      return null;
    });
  }

  /**
   * The full state a returning player needs (WEBSOCKET.md §6), with only what was already revealed. The
   * resyncing socket becomes the active one, so a reconnecting device takes over.
   */
  resync(userId: string, socketId: string, clientMsgId: string): Promise<Ack> {
    return this.runInQueue(async () => {
      const viewer = this.participants.find((candidate) => candidate.userId === userId);
      if (!viewer) return { clientMsgId, accepted: false, code: 'NOT_PARTICIPANT' };
      if (viewer.ready && !viewer.forfeited) viewer.activeSocketId = socketId;
      return Promise.resolve({ clientMsgId, accepted: true, snapshot: this.snapshotFor(viewer) });
    });
  }

  /** The user's last socket dropped: the battle goes on, and they have `reconnectGraceMs` to come back. */
  disconnect(userId: string): Promise<void> {
    return this.runInQueue(async () => {
      const participant = this.participants.find((candidate) => candidate.userId === userId);
      if (!participant || !participant.connected || participant.forfeited || this.status === 'FINISHED') return;
      participant.connected = false;
      const now = this.deps.clock.now();
      const graceUntil = new Date(now.getTime() + this.config.engine.reconnectGraceMs);
      await this.deps.repository.markParticipantDisconnected(participant.id, now);
      this.schedule(`grace:${participant.id}`, graceUntil, () => this.forfeitParticipant(participant, 'GRACE_EXPIRED'));
      await this.emit('player:disconnected', () => ({
        participantId: participant.id,
        graceUntil: graceUntil.toISOString(),
      }));
    });
  }

  reconnect(userId: string): Promise<void> {
    return this.runInQueue(async () => {
      const participant = this.participants.find((candidate) => candidate.userId === userId);
      if (!participant || participant.connected || participant.forfeited || this.status === 'FINISHED') return;
      participant.connected = true;
      this.cancel(`grace:${participant.id}`);
      await this.deps.repository.markParticipantDisconnected(participant.id, null);
      await this.emit('player:reconnected', () => ({ participantId: participant.id }));
    });
  }

  /** Stops every timer; used when the process shuts down. */
  stopTimers(): void {
    for (const timer of this.timers.values()) timer.cancel();
    this.timers.clear();
  }

  /**
   * Stops the timers, then waits for the work already queued (a timer that fired, a command being handled), so
   * nothing writes to the database after it has closed.
   */
  async stopAndFinishQueuedWork(): Promise<void> {
    this.stopped = true;
    this.stopTimers();
    let queued: Promise<unknown>;
    do {
      queued = this.queue;
      await queued;
    } while (queued !== this.queue);
  }

  // ---- command plumbing ----

  private runInQueue<T>(task: () => Promise<T>): Promise<T> {
    const run = this.queue.then(task, task);
    this.queue = run.catch((error: unknown) => {
      this.deps.logger.error(
        `Battle ${this.id}: ${error instanceof Error ? (error.stack ?? error.message) : String(error)}`,
      );
    });
    return run;
  }

  private handleCommand(
    userId: string,
    clientMsgId: string,
    handle: (participant: LiveParticipant) => Promise<RoundCommandOutcome>,
  ): Promise<Ack> {
    return this.runInQueue(async () => {
      const participant = this.participants.find((candidate) => candidate.userId === userId);
      if (!participant) return { clientMsgId, accepted: false, code: 'NOT_PARTICIPANT' };
      const key = `${participant.id}:${clientMsgId}`;
      const earlier = this.acks.get(key);
      if (earlier) return earlier;
      this.handlingClientMsgId = clientMsgId;
      try {
        const outcome = await handle(participant);
        const ack: Ack =
          typeof outcome === 'string'
            ? { clientMsgId, accepted: false, code: outcome }
            : outcome && outcome.accepted === false
              ? { clientMsgId, accepted: false, code: outcome.code, ...(outcome.data ? { data: outcome.data } : {}) }
              : { clientMsgId, accepted: true, ...(outcome ? { data: outcome.data } : {}) };
        this.acks.set(key, ack);
        return ack;
      } finally {
        this.handlingClientMsgId = null;
      }
    });
  }

  private findRoundCommandProblem(participant: LiveParticipant, socketId: string, roundNo: number): string | null {
    if (this.status !== 'IN_PROGRESS' || !this.runner) return 'INVALID_STATE';
    if (participant.activeSocketId !== socketId) return 'NOT_ACTIVE_SOCKET';
    if (roundNo < this.runner.roundNo) return 'ROUND_CLOSED';
    if (roundNo > this.runner.roundNo) return 'ROUND_NOT_CURRENT';
    return null;
  }

  private schedule(key: string, at: Date, task: () => Promise<void>): void {
    // Work still finishing during shutdown must not start new timers.
    if (this.stopped) return;
    this.cancel(key);
    this.timers.set(
      key,
      this.deps.timers.runAt(at, () => {
        this.timers.delete(key);
        void this.runInQueue(async () => {
          if (this.status !== 'FINISHED') await task();
        });
      }),
    );
  }

  private cancel(key: string): void {
    this.timers.get(key)?.cancel();
    this.timers.delete(key);
  }

  // ---- battle lifecycle ----

  /** 03 §4.2: start with whoever is ready if that is at least two, otherwise cancel. A bot alone does not count. */
  private async onReadyDeadline(): Promise<void> {
    if (this.status !== 'WAITING_READY') return;
    const ready = this.activeParticipants.filter((participant) => participant.ready);
    if (ready.length < 2 || !ready.some((participant) => participant.kind === 'HUMAN')) {
      await this.cancelBattle('READY_TIMEOUT');
      return;
    }
    for (const participant of this.activeParticipants.filter((candidate) => !candidate.ready)) {
      await this.forfeitParticipant(participant, 'NOT_READY');
    }
    if (this.status === 'WAITING_READY') await this.startBattle();
  }

  private async cancelBattle(reason: 'READY_TIMEOUT' | 'PLAYER_LEFT'): Promise<void> {
    await this.deps.repository.cancelBattle(this.id, this.deps.clock.now(), 'CANCELLED');
    await this.emit('battle:cancelled', () => ({ reason }));
    await this.finish();
  }

  /**
   * One participant is out for good. Mid-round, the rules release their buzz; then the battle ends when
   * no human is left (ABANDONED) or only one participant is (FORFEIT), as in 03 §4.3 step 8.
   */
  private async forfeitParticipant(participant: LiveParticipant, reason: ForfeitReason): Promise<void> {
    if (participant.forfeited || this.status === 'FINISHED') return;
    participant.forfeited = true;
    this.cancel(`grace:${participant.id}`);
    // If the room host leaves mid-battle, pass host control to the earliest-seated remaining human (ADR-0038).
    if (this.roomHostId === participant.id) {
      const nextHost = [...this.activeParticipants]
        .filter((candidate) => candidate.kind === 'HUMAN')
        .sort((a, b) => a.seat - b.seat)[0];
      this.roomHostId = nextHost?.id ?? null;
    }
    await this.deps.repository.markParticipantForfeited(participant.id, this.deps.clock.now());
    await this.emit('player:forfeited', () => ({ participantId: participant.id, reason }));

    if (this.status === 'WAITING_READY') {
      if (reason !== 'NOT_READY') await this.cancelBattle('PLAYER_LEFT');
      return;
    }
    await this.runner?.participantLeft(participant.id);
    if (!this.isBeingPlayed()) return;
    this.releaseHoldIfEveryoneIsReady();
    const active = this.activeParticipants;
    if (!active.some((candidate) => candidate.kind === 'HUMAN')) await this.abandon();
    else if (active.length < 2) await this.completeBattle('FORFEIT');
  }

  private async abandon(): Promise<void> {
    await this.deps.repository.abandonBattle(this.id, this.deps.clock.now());
    await this.emit('battle:completed', () => ({ endReason: 'ABANDONED', placements: [], pointsPending: false }));
    await this.finish();
  }

  private async startBattle(): Promise<void> {
    this.cancel('ready');
    this.status = 'IN_PROGRESS';
    const now = this.deps.clock.now();
    await this.deps.repository.markBattleStarted(this.id, now);
    await this.emit('battle:started', (viewer) => ({ startedAt: now.toISOString(), players: this.playersFor(viewer) }));
    await this.startSegment(0);
  }

  /** A segment starts fresh: its own scores, first mover and carry-over, as if its game were the whole battle. */
  private async startSegment(segmentIndex: number): Promise<void> {
    this.segmentIndex = segmentIndex;
    this.roundsPlayedInSegment = 0;
    for (const participant of this.participants) this.segmentScores.set(participant.id, 0);
    this.firstMoverId = null;
    this.lastRoundWinnerId = null;
    this.carryOver = undefined;
    // The previous game's last round is over: a snapshot during this segment's first-mover duel shows no round.
    this.runner = null;
    const segment = this.segment;
    await this.emit('segment:start', () => ({
      segmentNo: segment.segmentNo,
      gameType: segment.gameType,
      roundCount: segment.roundCount,
      firstRoundNo: this.firstRoundIndexOf(segmentIndex) + 1,
      config: this.publicConfig(),
    }));
    await this.decideFirstMoverThenStartRound();
  }

  /** `segment:end` with each player's places, then the next segment after a pause, or the end of the battle. */
  private async endSegment(now: Date): Promise<void> {
    const results = scoreSegment(
      new Map(
        this.activeParticipants.map((participant) => [participant.id, this.segmentScores.get(participant.id) ?? 0]),
      ),
      this.config.pointsPerPlayerBeaten,
    );
    this.segmentResults.push(results);
    await this.emit('segment:end', () => ({ segmentNo: this.segment.segmentNo, results }));
    if (this.segmentIndex + 1 < this.config.segments.length) {
      const nextSegment = this.segmentIndex + 1;
      await this.holdThenRun(this.firstRoundIndexOf(nextSegment) + 1, now, this.config.engine.betweenSegmentsMs, () =>
        this.startSegment(nextSegment),
      );
    } else {
      await this.completeBattle();
    }
  }

  /** Not read through a narrowed `this.status`: awaited work may have finished the battle. */
  private isBeingPlayed(): boolean {
    return this.status === 'IN_PROGRESS' || this.status === 'PICKING_FIRST';
  }

  // ---- the pause between rounds: «نكمل» (08 §2.5, ADR-0042) ----

  /**
   * Waits `minimumMs`, then runs `next`; with `engine.continueTimeoutMs` set it also waits for every player still in the
   * battle to say «نكمل», up to that deadline. Bots are ready at once.
   */
  private async holdThenRun(
    nextRoundNo: number,
    now: Date,
    minimumMs: number,
    next: () => Promise<void>,
  ): Promise<void> {
    const timeoutMs = this.config.engine.continueTimeoutMs;
    if (timeoutMs === undefined) {
      this.schedule('next-round', new Date(now.getTime() + minimumMs), next);
      return;
    }
    const bots = this.activeParticipants.filter((participant) => participant.kind === 'BOT').map((bot) => bot.id);
    const state = openContinueHold(nextRoundNo, bots, now, minimumMs, timeoutMs);
    this.hold = { state, next };
    await this.emitHold();
    this.schedule('hold-deadline', state.deadlineAt, () => this.releaseHold());
    this.releaseHoldIfEveryoneIsReady();
  }

  private releaseHoldIfEveryoneIsReady(): void {
    const hold = this.hold;
    if (!hold) return;
    const stillIn = this.activeParticipants.map((participant) => participant.id);
    const releaseAt = findContinueReleaseAt(hold.state, stillIn, this.deps.clock.now());
    if (releaseAt) this.schedule('hold-release', releaseAt, () => this.releaseHold());
  }

  private async releaseHold(): Promise<void> {
    const hold = this.hold;
    if (!hold) return;
    this.hold = null;
    this.cancel('hold-deadline');
    this.cancel('hold-release');
    if (this.isBeingPlayed()) await hold.next();
  }

  private async emitHold(): Promise<void> {
    const hold = this.hold;
    if (!hold) return;
    const view = this.holdView();
    if (view) await this.emit('battle:hold', () => view);
  }

  private holdView(): Record<string, unknown> | null {
    const hold = this.hold;
    if (!hold) return null;
    return {
      nextRoundNo: hold.state.nextRoundNo,
      deadlineAt: hold.state.deadlineAt.toISOString(),
      readyParticipantIds: hold.state.readyIds,
    };
  }

  // ---- first mover (08 §9.1, ADR-0023) ----

  /** Decides who moves first in the next round, then starts it. A rock-paper-scissors duel starts it once decided. */
  private async decideFirstMoverThenStartRound(): Promise<void> {
    const { firstMover, firstMoverAfterRound1 = 'ALTERNATE', rps } = this.game;
    const roundNo = this.nextRoundIndex() + 1;
    const active = this.activeParticipants.map((participant) => participant.id);
    if (firstMover === 'NONE') {
      this.firstMoverId = null;
      await this.startNextRound();
      return;
    }
    if (this.firstMoverId && firstMoverAfterRound1 !== 'RPS_EACH_ROUND') {
      const seatOrder = [...this.participants].sort((a, b) => a.seat - b.seat).map((participant) => participant.id);
      this.firstMoverId = chooseNextFirstMover(
        firstMoverAfterRound1,
        seatOrder,
        active,
        this.firstMoverId,
        this.lastRoundWinnerId,
      );
      await this.recordFirstMover({
        beforeRound: roundNo,
        winnerId: this.firstMoverId,
        decidedBy: firstMoverAfterRound1,
      });
      await this.startNextRound();
      return;
    }
    if (firstMover === 'RPS' && rps && active.length === 2) {
      this.status = 'PICKING_FIRST';
      this.duel = startRockPaperScissorsDuel([active[0], active[1]], rps.maxReplays);
      await this.openDuelAttempt();
      return;
    }
    // TODO(DEC-70): rooms with 3 or more players get a seeded random first mover instead of a duel.
    this.firstMoverId = active[Math.floor(this.deps.random.next() * active.length)];
    await this.recordFirstMover({ beforeRound: roundNo, winnerId: this.firstMoverId, decidedBy: 'RANDOM' });
    await this.startNextRound();
  }

  private async openDuelAttempt(): Promise<void> {
    const duel = this.duel;
    const rps = this.game.rps;
    if (!duel || !rps) return;
    const now = this.deps.clock.now();
    const deadline = new Date(now.getTime() + rps.pickMs);
    this.duelPickDeadlineAt = deadline;
    await this.emit('battle:rps-start', () => ({ attempt: duel.attempt, pickDeadlineAt: deadline.toISOString() }));
    this.schedule('rps-close', new Date(deadline.getTime() + this.config.engine.latencyGraceMs), () =>
      this.closeDuelAttempt(),
    );
    for (const bot of this.activeParticipants.filter((participant) => participant.kind === 'BOT')) {
      const delayMs = randomIntegerBetween(this.deps.random, rps.botPickDelayMs.min, rps.botPickDelayMs.max);
      this.schedule(`rps-bot:${bot.id}`, new Date(now.getTime() + delayMs), async () => {
        await this.takeRockPaperScissorsPick(bot.id, duel.attempt, drawRandomChoice(this.deps.random));
      });
    }
  }

  /** null when the pick is taken, otherwise the ack's error code. The attempt closes as soon as both have picked. */
  private async takeRockPaperScissorsPick(
    from: ParticipantId,
    attempt: number,
    choice: RockPaperScissorsChoice,
  ): Promise<string | null> {
    if (this.status !== 'PICKING_FIRST' || !this.duel) return 'INVALID_STATE';
    const rejection = findPickRejection(this.duel, from, attempt);
    if (rejection) return rejection;
    const deadline = this.duelPickDeadlineAt;
    if (!deadline || this.deps.clock.now().getTime() > deadline.getTime() + this.config.engine.latencyGraceMs) {
      return 'PICK_WINDOW_CLOSED';
    }
    this.duel = addPick(this.duel, from, choice);
    if (hasEveryonePicked(this.duel)) await this.closeDuelAttempt();
    return null;
  }

  /** Reveals both throws together; then the next attempt, or round 1 with the winner moving first. */
  private async closeDuelAttempt(): Promise<void> {
    const rps = this.game.rps;
    if (this.status !== 'PICKING_FIRST' || !this.duel || !rps) return;
    for (const key of [...this.timers.keys()]) if (key.startsWith('rps-')) this.cancel(key);
    const { duel, closed, decision } = closeAttempt(this.duel, this.deps.random);
    this.duelPickDeadlineAt = null;
    await this.emit('battle:rps-result', () => ({
      attempt: closed.attempt,
      picks: closed.picks,
      winnerId: decision?.winnerId ?? null,
      decidedBy: decision?.decidedBy ?? null,
    }));
    const nextAt = new Date(this.deps.clock.now().getTime() + rps.revealMs);
    if (!decision) {
      this.duel = duel;
      this.schedule('rps-next', nextAt, () => this.openDuelAttempt());
      return;
    }
    this.duel = null;
    this.firstMoverId = decision.winnerId;
    await this.recordFirstMover({
      beforeRound: this.nextRoundIndex() + 1,
      winnerId: decision.winnerId,
      decidedBy: decision.decidedBy,
      attempts: duel.closedAttempts.map(({ attempt, picks }) => ({ attempt, picks })),
    });
    this.schedule('rps-next', nextAt, async () => {
      this.status = 'IN_PROGRESS';
      await this.startNextRound();
    });
  }

  private async recordFirstMover(outcome: FirstMoverOutcome): Promise<void> {
    this.firstMoverOutcomes.push(outcome);
    await this.deps.repository.saveFirstMoverOutcomes(this.id, this.firstMoverOutcomes);
  }

  private async startNextRound(): Promise<void> {
    this.roundIndex = this.nextRoundIndex();
    this.roundsPlayedInSegment += 1;
    const roundNo = this.roundIndex + 1;
    const locales = [...new Set(this.participants.map((participant) => participant.locale))];
    const content = await this.deps.rounds.getContentForEngine(this.questionIds[this.roundIndex], locales);
    const host = this.roundHost();
    const latencyGraceMs = this.config.engine.latencyGraceMs;
    // The registry of 08 §2.2: the one place that picks a mechanic from the game type (segment gameType for content reuse, ADR-0038).
    switch (this.segment.gameType) {
      case 'GRID':
        this.runner = new GridRoundRunner(roundNo, content, this.game as GridGameSettings, latencyGraceMs, host);
        break;
      case 'MINES':
        this.runner = new MinesRoundRunner(roundNo, content, this.game as MinesGameSettings, latencyGraceMs, host);
        break;
      case 'AUCTION':
        this.runner = new AuctionRoundRunner(roundNo, content, this.game as AuctionGameSettings, latencyGraceMs, host);
        break;
      case 'HEX':
        this.runner = new HexRoundRunner(roundNo, content, this.game as HexGameSettings, latencyGraceMs, host);
        break;
      case 'LINEUP':
        this.runner = new LineupRoundRunner(roundNo, content, this.game as LineupGameSettings, latencyGraceMs, host);
        break;
      case 'ONE_TWO':
        this.runner = new OneTwoRoundRunner(roundNo, content, this.game as OneTwoGameSettings, latencyGraceMs, host);
        break;
      case 'IMPOSTER':
        this.runner = new ImposterRoundRunner(
          roundNo,
          content,
          this.game as ImposterGameSettings,
          latencyGraceMs,
          host,
        );
        break;
      case 'THREAD':
        this.runner = new ThreadRoundRunner(roundNo, content, this.game as ThreadGameSettings, latencyGraceMs, host);
        break;
      case 'BRIDGE':
        this.runner = new BridgeRoundRunner(roundNo, content, this.game as BridgeGameSettings, latencyGraceMs, host);
        break;
      case 'VAULT':
        this.runner = new VaultRoundRunner(roundNo, content, this.game as VaultGameSettings, latencyGraceMs, host);
        break;
      case 'HIGH_PRESS':
        this.runner = new HighPressRoundRunner(
          roundNo,
          content,
          this.game as HighPressGameSettings,
          latencyGraceMs,
          host,
        );
        break;
      case 'EXCLUSIVE':
        this.runner = new ExclusiveRoundRunner(
          roundNo,
          content,
          this.game as ExclusiveGameSettings,
          latencyGraceMs,
          host,
        );
        break;
      case 'RADAR':
        this.runner = new RadarRoundRunner(roundNo, content, this.game as RadarGameSettings, latencyGraceMs, host);
        break;
      case 'FORGED':
        this.runner = new ForgedRoundRunner(roundNo, content, this.game as ForgedGameSettings, latencyGraceMs, host);
        break;
      case 'WHO_HOLDS':
        this.runner = new WhoHoldsRoundRunner(
          roundNo,
          content,
          this.game as WhoHoldsGameSettings,
          latencyGraceMs,
          host,
        );
        break;
      case 'SIEGE':
        this.runner = new SiegeRoundRunner(roundNo, content, this.game as SiegeGameSettings, latencyGraceMs, host);
        break;
      default:
        this.runner = new RevealRoundRunner(roundNo, content, this.game as RevealGameSettings, latencyGraceMs, host);
    }
    this.roundActionCount = 0;
    await this.deps.repository.markRoundStarted(this.id, roundNo, this.deps.clock.now());
    await this.runner.start();
  }

  private roundHost(): RoundHost {
    return {
      gameType: this.segment.gameType,
      firstMoverId: this.firstMoverId,
      carryOver: this.carryOver,
      random: this.deps.random,
      checker: this.deps.checker,
      catalog: this.deps.catalog,
      linkGraph: this.deps.linkGraph,
      playerFacts: this.deps.playerFacts,
      answerRules: this.config.answers,
      now: () => this.deps.clock.now(),
      participants: () => this.participants,
      activeParticipantIds: () => this.activeParticipants.map((participant) => participant.id),
      roomHostParticipantId: () => this.roomHostId,
      emit: (type, dataFor) => this.emit(type, dataFor),
      emitTo: (participantId, type, dataFor) => this.emitTo(participantId, type, dataFor),
      warn: (message) => this.deps.logger.warn(`Battle ${this.id}: ${message}`),
      schedule: (key, at, task) => this.schedule(`round:${key}`, at, task),
      cancel: (key) => this.cancel(`round:${key}`),
      recordAction: (action) => this.recordRoundAction(action),
      endRound: (result, revealFor) => this.endRound(result, revealFor),
    };
  }

  private async recordRoundAction(action: RoundAction): Promise<void> {
    if (!this.runner) return;
    this.roundActionCount += 1;
    // A timeout, and the entries of an EXCLUSIVE reveal, belong to no command: the reveal records every entry of every
    // player at once, so none can carry the clientMsgId of the lock that closed the round.
    const isTimeout =
      action.kind === 'ANSWER_TIMEOUT' ||
      action.kind === 'TURN_TIMEOUT' ||
      action.kind === 'EXCLUSIVE_WRITE' ||
      action.kind === 'EXCLUSIVE_READ';
    await this.deps.repository.recordRoundAction(
      this.id,
      this.runner.roundNo,
      this.roundActionCount,
      action,
      isTimeout ? null : this.handlingClientMsgId,
    );
  }

  private async endRound(result: RoundResult, revealFor: ViewerData): Promise<void> {
    const runner = this.runner;
    if (!runner) return;
    for (const key of [...this.timers.keys()]) if (key.startsWith('round:')) this.cancel(key);
    const now = this.deps.clock.now();
    await this.deps.repository.closeRound(this.id, runner.roundNo, result, now);
    for (const [participantId, points] of Object.entries(result.points)) {
      this.scores.set(participantId, (this.scores.get(participantId) ?? 0) + points);
      this.segmentScores.set(participantId, (this.segmentScores.get(participantId) ?? 0) + points);
    }
    this.lastRoundWinnerId = result.winnerParticipantId;
    this.carryOver = result.carryOver;
    this.roundResults.push({
      roundNo: runner.roundNo,
      winnerParticipantIds: result.winnerParticipantId ? [result.winnerParticipantId] : [],
    });
    await this.emit('round:result', (viewer) => ({
      roundNo: runner.roundNo,
      // Sent only once the round is over, for POST /v1/questions/{id}/reports (08 §5.7).
      questionId: this.questionIds[runner.roundNo - 1],
      endReason: result.endReason,
      winnerParticipantIds: result.winnerParticipantId ? [result.winnerParticipantId] : [],
      reveal: revealFor(viewer),
      points: this.participants.map((participant) => ({
        participantId: participant.id,
        points: result.points[participant.id] ?? 0,
      })),
      scores: this.participants.map((participant) => ({
        participantId: participant.id,
        score: this.scores.get(participant.id) ?? 0,
      })),
    }));
    if (this.status !== 'IN_PROGRESS') return;
    if (this.roundsPlayedInSegment < this.segment.roundCount && !this.hasAnyoneReachedTargetScore()) {
      await this.holdThenRun(
        this.nextRoundIndex() + 1,
        now,
        this.config.engine.betweenRoundsMs + (result.holdMs ?? 0),
        () => this.decideFirstMoverThenStartRound(),
      );
    } else {
      await this.endSegment(now);
    }
  }

  /** A game type with `targetScore` ends its segment as soon as one score in it reaches it (08 §11.7, §19.1). */
  private hasAnyoneReachedTargetScore(): boolean {
    const target = this.game.targetScore;
    if (target === undefined || target === null) return false;
    return [...this.segmentScores.values()].some((score) => score >= target);
  }

  /** The battle's score of a player: raw points in a one-game battle, place points across segments otherwise. */
  private battleScoreOf(participantId: ParticipantId): number {
    if (this.config.segments.length === 1) return this.scores.get(participantId) ?? 0;
    return this.segmentResults.reduce(
      (sum, segment) => sum + (segment.find((line) => line.participantId === participantId)?.placePoints ?? 0),
      0,
    );
  }

  /** Those still in the battle are placed by score; those who left come after them, all as losses (DEC-33). */
  private async completeBattle(endReason: 'COMPLETED' | 'FORFEIT' = 'COMPLETED'): Promise<void> {
    const active = this.activeParticipants;
    const stillIn: Placement[] =
      this.config.segments.length === 1
        ? placeParticipantsByScore(
            new Map(active.map((participant) => [participant.id, this.scores.get(participant.id) ?? 0])),
          )
        : placeParticipantsBySegments(
            active.map((participant) => participant.id),
            this.segmentResults,
          );
    const left = this.participants
      .filter((participant) => participant.forfeited)
      .map((participant) => ({
        participantId: participant.id,
        score: this.battleScoreOf(participant.id),
        placement: active.length + 1,
        outcome: 'LOSS' as const,
      }));
    const placements = [...stillIn, ...left];
    const rule = this.config.leaderboardPoints?.rule ?? null;
    const leaderboardPoints = Object.fromEntries(
      placements.map(({ participantId, outcome }) => [
        participantId,
        this.participants.find((participant) => participant.id === participantId)?.kind === 'HUMAN'
          ? calculateLeaderboardPoints(rule, outcome, endReason)
          : 0,
      ]),
    );
    await this.deps.repository.completeBattle({
      battleId: this.id,
      endedAt: this.deps.clock.now(),
      endReason,
      placements,
      leaderboardPoints,
    });
    await this.emit('battle:completed', (viewer) => {
      const mine = placements.find((placement) => placement.participantId === viewer.id);
      const points = leaderboardPoints[viewer.id] ?? 0;
      return {
        endReason,
        you: { placement: mine?.placement, outcome: mine?.outcome, score: mine?.score, points },
        placements: placements.map(({ participantId, placement, score }) => ({ participantId, placement, score })),
        // The ledger and leaderboards update asynchronously (08 §6.1).
        pointsPending: points > 0,
      };
    });
    await this.finish();
  }

  private async finish(): Promise<void> {
    this.status = 'FINISHED';
    this.stopTimers();
    await this.deps.onFinished(this);
  }

  // ---- events ----

  private nextSeqFor(participantId: ParticipantId): number {
    const next = (this.seqByParticipant.get(participantId) ?? 0) + 1;
    this.seqByParticipant.set(participantId, next);
    return next;
  }

  private currentSeqFor(participantId: ParticipantId): number {
    return this.seqByParticipant.get(participantId) ?? 0;
  }

  /** One event to every human, each in their own locale (WEBSOCKET.md §2). */
  private async emit(type: string, dataFor: (viewer: LiveParticipant) => Record<string, unknown>): Promise<void> {
    const serverTime = this.deps.clock.now().toISOString();
    for (const viewer of this.participants) {
      if (!viewer.userId) continue;
      this.deps.notifier.sendToUser(viewer.userId, type, {
        battleId: this.id,
        seq: this.nextSeqFor(viewer.id),
        serverTime,
        type,
        // Every runner's round:start says which segment it belongs to (08 §19.5).
        data: type === 'round:start' ? { ...dataFor(viewer), segmentNo: this.segment.segmentNo } : dataFor(viewer),
      });
    }
    return Promise.resolve();
  }

  /** One private event to a single human participant, bumping only their `seq` (ADR-0038). */
  private async emitTo(
    participantId: ParticipantId,
    type: string,
    dataFor: (viewer: LiveParticipant) => Record<string, unknown>,
  ): Promise<void> {
    const viewer = this.participants.find((participant) => participant.id === participantId);
    if (!viewer?.userId) return Promise.resolve();
    this.deps.notifier.sendToUser(viewer.userId, type, {
      battleId: this.id,
      seq: this.nextSeqFor(viewer.id),
      serverTime: this.deps.clock.now().toISOString(),
      type,
      data: dataFor(viewer),
    });
    return Promise.resolve();
  }

  private snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    return {
      status: this.status,
      gameType: this.segment.gameType,
      segments: this.segmentList(),
      segmentNo: this.segment.segmentNo,
      config: this.publicConfig(),
      mode: this.mode,
      ...(this.roomId ? { roomId: this.roomId } : {}),
      players: this.playersFor(viewer),
      ...this.firstMoverSnapshotFor(viewer),
      ...(this.runner ? { currentRound: this.runner.snapshotFor(viewer) } : {}),
      ...(this.hold ? { hold: this.holdView() } : {}),
      rounds: this.roundResults,
      scores: this.participants.map((participant) => ({
        participantId: participant.id,
        score: this.scores.get(participant.id) ?? 0,
      })),
      seq: this.currentSeqFor(viewer.id),
    };
  }

  /** The duel as far as it was revealed: the viewer learns only whether they picked themselves (08 §9.1). */
  private firstMoverSnapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const duel = this.duel;
    if (this.status === 'PICKING_FIRST' && duel) {
      return {
        firstMover: {
          attempt: duel.attempt,
          pickDeadlineAt: this.duelPickDeadlineAt?.toISOString() ?? null,
          youPicked: duel.picks.some((pick) => pick.participantId === viewer.id),
          attempts: duel.closedAttempts,
        },
      };
    }
    return this.firstMoverId ? { firstMover: { participantId: this.firstMoverId } } : {};
  }

  private playersFor(viewer: LiveParticipant): Record<string, unknown>[] {
    return this.participants.map((participant) => ({
      participantId: participant.id,
      kind: participant.kind,
      seat: participant.seat,
      ...(participant.forfeited ? { forfeited: true } : {}),
      ...(participant.user ? { user: participant.user } : {}),
      ...(participant.bot ? { bot: { displayName: participant.bot.profile.displayNames[viewer.locale] } } : {}),
    }));
  }

  /** Every segment's game and rounds (public from `battle:found` on), with the results of those already played. */
  private segmentList(): Record<string, unknown>[] {
    return this.config.segments.map((segment, index) => ({
      segmentNo: segment.segmentNo,
      gameType: segment.gameType,
      roundCount: segment.roundCount,
      ...(this.segmentResults[index] ? { results: this.segmentResults[index] } : {}),
    }));
  }

  /** What a client may know about the current segment's rules: timers and attempts, never content (WEBSOCKET.md §4.3). */
  private publicConfig(): Record<string, unknown> {
    const hidden = new Set(['enabled', 'points', 'selection']);
    const rules = Object.fromEntries(Object.entries(this.game).filter(([key]) => !hidden.has(key)));
    // Bot timing stays on the server: it would tell a player when the bot is about to pick.
    if (this.game.rps) {
      const { pickMs, maxReplays, revealMs } = this.game.rps;
      rules['rps'] = { pickMs, maxReplays, revealMs };
    }
    return {
      ...rules,
      roundCount: this.segment.roundCount,
      betweenRoundsMs: this.config.engine.betweenRoundsMs,
      answerMaxLength: this.config.answers.maxLength,
    };
  }
}
