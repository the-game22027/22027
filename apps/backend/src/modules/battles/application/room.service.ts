import {
  type BeforeApplicationShutdown,
  Inject,
  Injectable,
  Logger,
  type OnApplicationBootstrap,
} from '@nestjs/common';
import { randomInt } from 'node:crypto';
import { Transactional } from '@nestjs-cls/transactional';
import { type GameType, TopicQuery } from '@modules/question-bank';
import { SocialQuery } from '@modules/social';
import { type PublicUser, UsersFacade } from '@modules/users';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock, ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { RoomActionRefusedError } from '../domain/battle-errors';
import { buildRoomInviteUrl, generateRoomCode, normalizeRoomCode } from '../domain/rooms/room-code';
import {
  findHostAfterLeaving,
  findJoinRefusal,
  findSegmentListRefusal,
  findStartRefusal,
  findTopicListRefusal,
  isMemberOfRoom,
  type RoomFacts,
} from '../domain/rooms/room-rules';
import { BattleEngine, NoPlayableContentError } from './battle-engine';
import {
  BATTLE_SETTINGS,
  type BattleSettings,
  findGameSettings,
  findPlayerCount,
  type RoomDifficultyLevel,
} from './battle-settings';
import { ACTIVITY_GUARD, type Activity, type ActivityGuard } from './ports/activity-guard';
import { BATTLE_NOTIFIER, type BattleNotifier } from './ports/battle-notifier';
import { ROOM_INVITE_REPOSITORY, type RoomInviteRepository } from './ports/room-invite-repository';
import { ROOM_REPOSITORY, type RoomRepository, type StoredRoom } from './ports/room-repository';
import { RoomInviteService } from './room-invite.service';
import { describeRoomSegments, findSegmentChoicesOfRoom, type RoomSegmentChoice } from './room-segments';
import { type ScheduledTimer, TIMER_SCHEDULER, type TimerScheduler } from './ports/timer-scheduler';

const roomActivity = (roomId: string): Activity => `ROOM:${roomId}`;
// A fresh code collides with a live room about once in millions; a few tries are plenty (03 §3.4 step 1).
const CODE_TRIES = 5;

/** A room as players see it (API.md §5 `BattleRoom`, WEBSOCKET.md `BattleRoomSnapshot`). */
export interface RoomView {
  id: string;
  code: string;
  /** The room link to share (03 §3.6): opens the app, or a page with the code. */
  inviteUrl: string;
  status: StoredRoom['status'];
  host: PublicUser;
  members: { user: PublicUser; joinedAt: string }[];
  maxPlayers: number;
  /** The first segment's game. */
  gameType: GameType;
  /** The host's games in order, each with its question count (08 §19.4). */
  segments: { gameType: GameType; roundCount: number }[];
  expiresAt: string;
  currentBattleId: string | null;
  createdAt: string;
  topics: string[];
  difficultyLevel: RoomDifficultyLevel;
}

const refuse = (code: ConstructorParameters<typeof RoomActionRefusedError>[0]): never => {
  throw new RoomActionRefusedError(code);
};

const factsOf = (room: StoredRoom): RoomFacts => ({
  status: room.status,
  hostUserId: room.hostUserId,
  members: room.members,
  maxPlayers: room.config.maxPlayers,
  expiresAt: room.expiresAt,
});

/**
 * Private rooms (03 §3.4): a lobby with a code that plays battles and rematches. Joins, leaves and starts lock the
 * room row, so the last seat, a join during a start and a double start are decided one at a time.
 *
 * `startBattle` is the second of the two entry points where a play-access check will go (ADR-0016).
 */
@Injectable()
export class RoomService implements OnApplicationBootstrap, BeforeApplicationShutdown {
  private readonly logger = new Logger(RoomService.name);
  private readonly idleTimers = new Map<string, ScheduledTimer>();
  /** Set at shutdown: the boot scan and late timers must not schedule or run anything after it. */
  private stopped = false;

  constructor(
    @Inject(ROOM_REPOSITORY) private readonly rooms: RoomRepository,
    @Inject(ROOM_INVITE_REPOSITORY) private readonly invites: RoomInviteRepository,
    private readonly roomInvites: RoomInviteService,
    private readonly engine: BattleEngine,
    private readonly users: UsersFacade,
    private readonly social: SocialQuery,
    private readonly topics: TopicQuery,
    @Inject(ACTIVITY_GUARD) private readonly activities: ActivityGuard,
    @Inject(BATTLE_NOTIFIER) private readonly notifier: BattleNotifier,
    @Inject(TIMER_SCHEDULER) private readonly timers: TimerScheduler,
    @Inject(BATTLE_SETTINGS) private readonly settings: BattleSettings,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    private readonly appConfig: AppConfig,
  ) {}

  /**
   * Room battles return the room to its lobby. A previous process's battles were abandoned at boot, so their rooms
   * go back to the lobby too, and every live room gets its idle timer again. In the background: the boot never
   * waits for Postgres.
   */
  onApplicationBootstrap(): void {
    this.engine.whenRoomBattleEnds((roomId, battleId) => this.returnToLobby(roomId, battleId));
    void (async () => {
      for (const room of await this.rooms.findLiveRooms()) {
        if (this.stopped) return;
        if (room.status === 'IN_BATTLE') await this.returnToLobby(room.id, null);
        else this.scheduleIdleClose(room.id, room.expiresAt);
      }
    })().catch((error: unknown) => {
      this.logger.error(`Room timers did not start: ${error instanceof Error ? error.message : String(error)}`);
    });
  }

  beforeApplicationShutdown(): void {
    this.stopped = true;
    for (const timer of this.idleTimers.values()) timer.cancel();
    this.idleTimers.clear();
  }

  async createRoom(userId: string, gameType: GameType): Promise<RoomView> {
    if (!findGameSettings(this.settings, gameType)?.enabled) refuse('GAME_TYPE_UNAVAILABLE');
    const roomId = this.ids.next();
    if (!(await this.activities.claimActivity(userId, roomActivity(roomId)))) refuse('PLAYER_BUSY');
    const now = this.clock.now();
    const expiresAt = this.idleDeadlineFrom(now);
    try {
      let inserted = false;
      for (let attempt = 0; attempt < CODE_TRIES && !inserted; attempt += 1) {
        inserted = await this.rooms.insertRoom({
          id: roomId,
          code: generateRoomCode((max) => randomInt(max)),
          hostUserId: userId,
          gameType,
          config: { maxPlayers: this.settings.rooms.maxPlayers, difficultyLevel: 'MIXED', topics: [] },
          createdAt: now,
          expiresAt,
        });
      }
      if (!inserted) throw new Error(`No free room code after ${String(CODE_TRIES)} tries`);
    } catch (error) {
      await this.activities.releaseActivity(userId, roomActivity(roomId));
      throw error;
    }
    this.scheduleIdleClose(roomId, expiresAt);
    return this.viewOf(await this.requireRoom(roomId));
  }

  async joinRoom(userId: string, typedCode: string): Promise<RoomView> {
    const roomId = await this.rooms.findLiveRoomIdByCode(normalizeRoomCode(typedCode));
    if (!roomId) return refuse('ROOM_NOT_FOUND');
    const alreadyIn = (await this.activities.findActivity(userId)) === roomActivity(roomId);
    if (!alreadyIn && !(await this.activities.claimActivity(userId, roomActivity(roomId)))) refuse('PLAYER_BUSY');
    let room: StoredRoom;
    try {
      room = await this.joinLockedRoom(roomId, userId);
    } catch (error) {
      if (!alreadyIn) await this.activities.releaseActivity(userId, roomActivity(roomId));
      throw error;
    }
    const view = await this.viewOf(room);
    this.notifyMembers(room, 'room:updated', { room: view });
    this.scheduleIdleClose(room.id, room.expiresAt);
    return view;
  }

  async getRoom(userId: string, roomId: string): Promise<RoomView> {
    const room = await this.rooms.findRoom(roomId);
    if (!room || room.status === 'CLOSED' || !isMemberOfRoom(factsOf(room), userId)) return refuse('ROOM_NOT_FOUND');
    return this.viewOf(room);
  }

  /** The room the user is in, for play-state and reconnects; null when none. */
  async findRoomOfUser(userId: string): Promise<RoomView | null> {
    const roomId = await this.rooms.findLiveRoomIdOfUser(userId);
    const room = roomId ? await this.rooms.findRoom(roomId) : null;
    return room ? this.viewOf(room) : null;
  }

  /**
   * The host changes the games, the topics or the level while in the lobby (ADR-0020, 08 §8.1, §19.4). `gameType`
   * alone makes a one-game list; `segments` replaces the list and wins over `gameType`. `topics: []` is General.
   */
  async updateRoom(
    userId: string,
    roomId: string,
    change: {
      gameType?: GameType;
      segments?: RoomSegmentChoice[];
      topics?: string[];
      difficultyLevel?: RoomDifficultyLevel;
    },
  ): Promise<RoomView> {
    const segments = change.segments ?? (change.gameType ? [{ gameType: change.gameType, roundCount: null }] : null);
    if (segments) {
      if (segments.some(({ gameType }) => !findGameSettings(this.settings, gameType)?.enabled)) {
        refuse('GAME_TYPE_UNAVAILABLE');
      }
      if (
        segments.length > 1 &&
        segments.some(({ gameType }) => findGameSettings(this.settings, gameType)?.playsAlone === true)
      ) {
        refuse('GAME_PLAYS_ALONE');
      }
      const refusal = findSegmentListRefusal(
        segments,
        this.settings.rooms.segments,
        (gameType) => findGameSettings(this.settings, gameType)?.roundCount ?? 0,
      );
      if (refusal) refuse(refusal);
    }
    if (change.topics) {
      if (findTopicListRefusal(change.topics, this.settings.rooms.maxTopics)) refuse('INVALID_TOPICS');
      if ((await this.topics.findUnknownTopicSlugs(change.topics)).length > 0) refuse('INVALID_TOPICS');
    }
    const room = await this.updateLockedRoom(userId, roomId, {
      ...(segments ? { segments } : {}),
      ...(change.topics ? { topics: change.topics } : {}),
      ...(change.difficultyLevel ? { difficultyLevel: change.difficultyLevel } : {}),
    });
    const view = await this.viewOf(room);
    this.notifyMembers(room, 'room:updated', { room: view });
    this.scheduleIdleClose(room.id, room.expiresAt);
    return view;
  }

  /**
   * A member leaves, or the host removes one (lobby only). Host passes to the earliest-joined member; the last one
   * out closes the room. Leaving during a battle also forfeits it.
   */
  async leaveRoom(userId: string, roomId: string, leavingUserId: string): Promise<void> {
    const { before, after } = await this.leaveLockedRoom(userId, roomId, leavingUserId);
    await this.activities.releaseActivity(leavingUserId, roomActivity(roomId));
    if (before.status === 'IN_BATTLE' && before.currentBattleId) {
      await this.engine.forfeit(before.currentBattleId, leavingUserId, `room-leave:${this.ids.next()}`);
    }
    if (leavingUserId !== userId) {
      this.sendRoomEvent(leavingUserId, after, 'room:removed', { roomId });
    }
    if (after.status === 'CLOSED') {
      this.cancelIdleClose(roomId);
      await this.roomInvites.endPendingInvitesOfRoom(after);
      return;
    }
    this.notifyMembers(after, 'room:updated', { room: await this.viewOf(after) });
    this.scheduleIdleClose(after.id, after.expiresAt);
  }

  async closeRoom(userId: string, roomId: string): Promise<void> {
    const room = await this.closeLockedRoom(userId, roomId);
    await this.releaseMembersAndAnnounceClosed(room, 'HOST_CLOSED');
  }

  /**
   * Starts a battle of the room's game type with every present member. A second tap while the battle runs returns
   * the same battle id. Fails with NOT_ENOUGH_CONTENT when the topics and level leave no playable questions.
   */
  async startBattle(userId: string, roomId: string): Promise<string> {
    const { room, battleId, isNew } = await this.startLockedRoom(userId, roomId);
    if (!isNew) return battleId;
    const level = room.config.difficultyLevel;
    try {
      await this.engine.createRoomBattle({
        battleId,
        roomId,
        hostUserId: room.hostUserId,
        segments: findSegmentChoicesOfRoom(room),
        userIds: room.members.map((member) => member.userId),
        difficulties: level === 'MIXED' ? null : this.settings.rooms.difficultyLevels[level],
        topics: room.config.topics,
      });
    } catch (error) {
      await this.returnToLobby(roomId, battleId);
      if (error instanceof NoPlayableContentError) refuse('NOT_ENOUGH_CONTENT');
      throw error;
    }
    await this.roomInvites.endPendingInvitesOfRoom(room);
    this.notifyMembers(room, 'room:updated', { room: await this.viewOf(room) });
    return battleId;
  }

  // ---- inside the room lock ----

  @Transactional()
  private async joinLockedRoom(roomId: string, userId: string): Promise<StoredRoom> {
    const room = await this.rooms.lockRoom(roomId);
    if (!room) return refuse('ROOM_NOT_FOUND');
    const now = this.clock.now();
    const refusal = findJoinRefusal(factsOf(room), userId, now);
    if (refusal) return refuse(refusal);
    if (isMemberOfRoom(factsOf(room), userId)) return room;
    // A block with any member looks exactly like a wrong code (03 §3.4 step 3).
    const blockedPairs = await this.social.findBlockedPairs([userId, ...room.members.map((member) => member.userId)]);
    if (blockedPairs.some((pair) => pair.includes(userId))) return refuse('ROOM_NOT_FOUND');
    await this.rooms.saveMemberJoined(roomId, userId, now);
    await this.invites.acceptPendingInvitesOfRoom(roomId, userId, now);
    await this.rooms.updateRoom(roomId, { activityAt: now, expiresAt: this.idleDeadlineFrom(now) });
    return this.requireRoom(roomId);
  }

  @Transactional()
  private async updateLockedRoom(
    userId: string,
    roomId: string,
    change: { segments?: RoomSegmentChoice[]; topics?: string[]; difficultyLevel?: RoomDifficultyLevel },
  ): Promise<StoredRoom> {
    const room = await this.lockRoomOfMember(roomId, userId);
    if (room.hostUserId !== userId) return refuse('ROOM_NOT_HOST');
    if (room.status !== 'LOBBY') return refuse('ROOM_NOT_IN_LOBBY');
    const now = this.clock.now();
    const config = {
      ...room.config,
      ...(change.segments ? { segments: change.segments } : {}),
      ...(change.topics ? { topics: change.topics } : {}),
      ...(change.difficultyLevel ? { difficultyLevel: change.difficultyLevel } : {}),
    };
    await this.rooms.updateRoom(roomId, {
      ...(change.segments ? { gameType: change.segments[0].gameType } : {}),
      ...(change.segments || change.topics || change.difficultyLevel ? { config } : {}),
      activityAt: now,
      expiresAt: this.idleDeadlineFrom(now),
    });
    return this.requireRoom(roomId);
  }

  @Transactional()
  private async leaveLockedRoom(
    userId: string,
    roomId: string,
    leavingUserId: string,
  ): Promise<{ before: StoredRoom; after: StoredRoom }> {
    const room = await this.lockRoomOfMember(roomId, userId);
    if (leavingUserId !== userId) {
      if (room.hostUserId !== userId) return refuse('ROOM_NOT_HOST');
      if (room.status !== 'LOBBY') return refuse('ROOM_NOT_IN_LOBBY');
      if (!isMemberOfRoom(factsOf(room), leavingUserId)) return refuse('ROOM_NOT_FOUND');
    }
    const now = this.clock.now();
    await this.rooms.saveMemberLeft(roomId, leavingUserId, now, leavingUserId === userId ? null : userId);
    const host = findHostAfterLeaving(factsOf(room), leavingUserId);
    if (host === null && room.status === 'LOBBY') {
      await this.rooms.updateRoom(roomId, { status: 'CLOSED', closedAt: now, closeReason: 'EMPTY' });
    } else {
      // The last member leaving a battle closes the room when the battle ends (`returnToLobby`).
      await this.rooms.updateRoom(roomId, {
        ...(host ? { hostUserId: host } : {}),
        activityAt: now,
        expiresAt: this.idleDeadlineFrom(now),
      });
    }
    return { before: room, after: await this.requireRoom(roomId) };
  }

  @Transactional()
  private async closeLockedRoom(userId: string, roomId: string): Promise<StoredRoom> {
    const room = await this.lockRoomOfMember(roomId, userId);
    if (room.hostUserId !== userId) return refuse('ROOM_NOT_HOST');
    if (room.status !== 'LOBBY') return refuse('ROOM_NOT_IN_LOBBY');
    await this.rooms.updateRoom(roomId, { status: 'CLOSED', closedAt: this.clock.now(), closeReason: 'HOST_CLOSED' });
    return room;
  }

  @Transactional()
  private async startLockedRoom(
    userId: string,
    roomId: string,
  ): Promise<{ room: StoredRoom; battleId: string; isNew: boolean }> {
    const room = await this.lockRoomOfMember(roomId, userId);
    if (room.status === 'IN_BATTLE' && room.currentBattleId && room.hostUserId === userId) {
      return { room, battleId: room.currentBattleId, isNew: false };
    }
    // Every segment's game must be on and fit the members present (08 §19.4).
    for (const { gameType } of findSegmentChoicesOfRoom(room)) {
      const game = findGameSettings(this.settings, gameType);
      if (!game?.enabled) return refuse('GAME_TYPE_UNAVAILABLE');
      const refusal = findStartRefusal(factsOf(room), userId, findPlayerCount(game));
      if (refusal) return refuse(refusal);
    }
    const battleId = this.ids.next();
    await this.rooms.updateRoom(roomId, {
      status: 'IN_BATTLE',
      currentBattleId: battleId,
      activityAt: this.clock.now(),
    });
    return { room: await this.requireRoom(roomId), battleId, isNew: true };
  }

  @Transactional()
  private async returnLockedRoomToLobby(
    roomId: string,
    battleId: string | null,
  ): Promise<{ room: StoredRoom; closed: boolean } | null> {
    const room = await this.rooms.lockRoom(roomId);
    if (!room || room.status !== 'IN_BATTLE' || (battleId !== null && room.currentBattleId !== battleId)) return null;
    const now = this.clock.now();
    const closed = room.members.length === 0;
    await this.rooms.updateRoom(
      roomId,
      closed
        ? { status: 'CLOSED', currentBattleId: null, closedAt: now, closeReason: 'EMPTY' }
        : { status: 'LOBBY', currentBattleId: null, activityAt: now, expiresAt: this.idleDeadlineFrom(now) },
    );
    return { room: await this.requireRoom(roomId), closed };
  }

  @Transactional()
  private async closeLockedRoomIfIdle(roomId: string): Promise<StoredRoom | null> {
    const room = await this.rooms.lockRoom(roomId);
    if (!room || room.status !== 'LOBBY' || room.expiresAt.getTime() > this.clock.now().getTime()) return null;
    await this.rooms.updateRoom(roomId, { status: 'CLOSED', closedAt: this.clock.now(), closeReason: 'IDLE' });
    return room;
  }

  // ---- after the lock ----

  /** After a battle (or a failed start), rematches are possible again (DEC-42); an empty room closes. */
  private async returnToLobby(roomId: string, battleId: string | null): Promise<void> {
    const result = await this.returnLockedRoomToLobby(roomId, battleId);
    if (!result) return;
    if (result.closed) {
      this.cancelIdleClose(roomId);
      await this.roomInvites.endPendingInvitesOfRoom(result.room);
      return;
    }
    this.notifyMembers(result.room, 'room:updated', { room: await this.viewOf(result.room) });
    this.scheduleIdleClose(roomId, result.room.expiresAt);
  }

  private async closeIfIdle(roomId: string): Promise<void> {
    this.idleTimers.delete(roomId);
    if (this.stopped) return;
    const room = await this.closeLockedRoomIfIdle(roomId);
    if (room) {
      await this.releaseMembersAndAnnounceClosed(room, 'IDLE');
      return;
    }
    // Still in use (a battle, or activity moved the deadline): look again at its current deadline.
    const current = await this.rooms.findRoom(roomId);
    if (current && current.status !== 'CLOSED') {
      const later = Math.max(current.expiresAt.getTime(), this.clock.now().getTime() + this.settings.rooms.idleMs);
      this.scheduleIdleClose(roomId, current.status === 'LOBBY' ? current.expiresAt : new Date(later));
    }
  }

  private async releaseMembersAndAnnounceClosed(room: StoredRoom, reason: 'HOST_CLOSED' | 'IDLE'): Promise<void> {
    this.cancelIdleClose(room.id);
    for (const member of room.members) await this.activities.releaseActivity(member.userId, roomActivity(room.id));
    this.notifyMembers(room, 'room:closed', { roomId: room.id, reason });
    await this.roomInvites.endPendingInvitesOfRoom(room);
  }

  private scheduleIdleClose(roomId: string, at: Date): void {
    if (this.stopped) return;
    this.idleTimers.get(roomId)?.cancel();
    this.idleTimers.set(
      roomId,
      this.timers.runAt(at, () => {
        this.closeIfIdle(roomId).catch((error: unknown) => {
          this.logger.error(
            `Room ${roomId} idle check failed: ${error instanceof Error ? error.message : String(error)}`,
          );
        });
      }),
    );
  }

  private cancelIdleClose(roomId: string): void {
    this.idleTimers.get(roomId)?.cancel();
    this.idleTimers.delete(roomId);
  }

  private async lockRoomOfMember(roomId: string, userId: string): Promise<StoredRoom> {
    const room = await this.rooms.lockRoom(roomId);
    if (!room || room.status === 'CLOSED' || !isMemberOfRoom(factsOf(room), userId)) return refuse('ROOM_NOT_FOUND');
    return room;
  }

  private async requireRoom(roomId: string): Promise<StoredRoom> {
    const room = await this.rooms.findRoom(roomId);
    if (!room) throw new Error(`Room ${roomId} vanished`);
    return room;
  }

  private idleDeadlineFrom(now: Date): Date {
    return new Date(now.getTime() + this.settings.rooms.idleMs);
  }

  private async viewOf(room: StoredRoom): Promise<RoomView> {
    const ids = [...new Set([room.hostUserId, ...room.members.map((member) => member.userId)])];
    const users = new Map((await this.users.findPublicUsers(ids)).map((user) => [user.id, user]));
    const userOf = (id: string): PublicUser =>
      users.get(id) ?? { id, displayName: '', username: null, avatarUrl: null };
    return {
      id: room.id,
      code: room.code,
      inviteUrl: buildRoomInviteUrl(this.appConfig.roomLinks.baseUrl, room.code),
      status: room.status,
      host: userOf(room.hostUserId),
      members: room.members.map((member) => ({ user: userOf(member.userId), joinedAt: member.joinedAt.toISOString() })),
      maxPlayers: room.config.maxPlayers,
      gameType: room.gameType,
      segments: describeRoomSegments(room, this.settings),
      expiresAt: room.expiresAt.toISOString(),
      currentBattleId: room.currentBattleId,
      createdAt: room.createdAt.toISOString(),
      topics: room.config.topics,
      difficultyLevel: room.config.difficultyLevel,
    };
  }

  /** Room events carry the room's `version` so a client can drop stale ones (WEBSOCKET.md §2). */
  private notifyMembers(room: StoredRoom, type: string, data: Record<string, unknown>): void {
    for (const member of room.members) this.sendRoomEvent(member.userId, room, type, data);
  }

  private sendRoomEvent(userId: string, room: StoredRoom, type: string, data: Record<string, unknown>): void {
    this.notifier.sendToUser(userId, type, {
      roomId: room.id,
      version: room.version,
      serverTime: this.clock.now().toISOString(),
      type,
      data,
    });
  }
}
