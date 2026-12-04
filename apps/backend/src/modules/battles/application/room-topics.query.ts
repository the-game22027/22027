import { Inject, Injectable } from '@nestjs/common';
import { type GameType, TopicQuery } from '@modules/question-bank';
import { UsersFacade } from '@modules/users';
import {
  BATTLE_SETTINGS,
  type BattleSettings,
  findGameSettings,
  type GameSettings,
  type RoomDifficultyLevel,
  type RoomSettings,
} from './battle-settings';

/** A topic a host can pick, with how many rounds each room level would draw from (API.md `BattleTopic`). */
export interface RoomTopicView {
  slug: string;
  name: string;
  counts: Record<RoomDifficultyLevel, number>;
}

/**
 * The rounds a room level draws from, the way the engine picks them (08 §8.1): a level replaces the game's own
 * difficulties, `MIXED` keeps them, and a game that ignores the room level shows its own count at every level.
 */
export function countRoundsPerRoomLevel(
  roundsByDifficulty: Partial<Record<number, number>>,
  levels: RoomSettings['difficultyLevels'],
  selection: GameSettings['selection'],
): Record<RoomDifficultyLevel, number> {
  const countRoundsOf = (difficulties: readonly number[] | null) =>
    Object.entries(roundsByDifficulty)
      .filter(([difficulty]) => difficulties === null || difficulties.includes(Number(difficulty)))
      .reduce((sum, [, rounds]) => sum + (rounds ?? 0), 0);
  const mixed = countRoundsOf(selection.difficulties);
  const followsRoomLevel = selection.followsRoomLevel !== false;
  return {
    MIXED: mixed,
    EASY: followsRoomLevel ? countRoundsOf(levels.EASY) : mixed,
    MEDIUM: followsRoomLevel ? countRoundsOf(levels.MEDIUM) : mixed,
    HARD: followsRoomLevel ? countRoundsOf(levels.HARD) : mixed,
  };
}

/** `GET /v1/battle-topics` (API.md §6): what a host can filter a game on, in the caller's language. */
@Injectable()
export class RoomTopicsQuery {
  constructor(
    private readonly topics: TopicQuery,
    private readonly users: UsersFacade,
    @Inject(BATTLE_SETTINGS) private readonly settings: BattleSettings,
  ) {}

  /**
   * Topics with playable rounds of the game in the caller's locale, the one battles pick content in. Seen questions
   * are not subtracted; a disabled game has none.
   */
  async findTopicsForGame(userId: string, gameType: GameType): Promise<RoomTopicView[]> {
    const game = findGameSettings(this.settings, gameType);
    const account = await this.users.getAccount(userId);
    if (!game?.enabled || !account) return [];
    const contentType = game.contentGameType ?? gameType;
    const topics = await this.topics.findTopicsWithRoundCounts(
      contentType,
      account.locale,
      'minAnswersPerCell' in game ? game.minAnswersPerCell : undefined,
    );
    return topics
      .map((topic) => ({
        slug: topic.slug,
        name: topic.names[account.locale],
        counts: countRoundsPerRoomLevel(topic.roundsByDifficulty, this.settings.rooms.difficultyLevels, game.selection),
      }))
      .filter((topic) => topic.counts.MIXED > 0);
  }
}
