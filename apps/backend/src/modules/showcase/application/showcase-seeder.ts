import { Inject, Injectable } from '@nestjs/common';
import { PasswordSignInService } from '@modules/auth';
import { FootballQuery, FootballSyncService, MatchSimulator, type MatchView } from '@modules/football';
import { PredictionQuery, PredictionsFacade } from '@modules/predictions';
import { SocialFacade, SocialQuery } from '@modules/social';
import { UsersFacade } from '@modules/users';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock, DomainError } from '@shared/kernel';
import {
  assignMatchesToSlots,
  BLOCKED_PEOPLE,
  type CandidateMatch,
  friendPredicts,
  FRIENDS,
  INCOMING_REQUESTERS,
  MATCH_SLOTS,
  type MatchSlot,
  OUTGOING_ADDRESSEES,
  type PlannedPerson,
  pickScore,
  SHOWCASE_PERSON,
  showcasePredicts,
} from '../domain/showcase-plan';

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;
const SEED_DEVICE = { userAgent: 'dev:seed-showcase' };

export interface SeedReport {
  readonly lines: string[];
}

/**
 * Builds the world of the showcase account (UI overhaul F16) only through the other modules' public
 * entries, so every rule they enforce still applies. Each step looks at what already exists first, so a
 * second run changes nothing.
 */
@Injectable()
export class ShowcaseSeeder {
  constructor(
    private readonly users: UsersFacade,
    private readonly passwordSignIn: PasswordSignInService,
    private readonly social: SocialFacade,
    private readonly socialQuery: SocialQuery,
    private readonly predictions: PredictionsFacade,
    private readonly predictionQuery: PredictionQuery,
    private readonly football: FootballQuery,
    private readonly footballSync: FootballSyncService,
    private readonly simulator: MatchSimulator,
    private readonly config: AppConfig,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async seed(password: string): Promise<SeedReport> {
    if (this.config.isProduction) throw new Error('dev:seed-showcase is refused when NODE_ENV=production');
    const lines: string[] = [];
    const showcaseId = await this.ensureShowcaseAccount(password, lines);
    const ids = await this.ensureOtherPeople(lines);
    const matches = await this.ensureMatchesAndPredictions(showcaseId, ids, lines);
    await this.ensureFriendships(showcaseId, ids, lines);
    await this.ensureFavouriteTeam(showcaseId, matches, lines);
    return { lines };
  }

  private async ensureShowcaseAccount(password: string, lines: string[]): Promise<string> {
    const existing = await this.users.findUserIdByUsername(SHOWCASE_PERSON.username);
    if (existing) {
      lines.push(`account ${SHOWCASE_PERSON.username}: already there (its password is not changed)`);
      await this.ensureDisplayName(existing, SHOWCASE_PERSON);
      return existing;
    }
    const { userId } = await this.passwordSignIn.register(SHOWCASE_PERSON.username, password, SEED_DEVICE);
    await this.ensureDisplayName(userId, SHOWCASE_PERSON);
    lines.push(`account ${SHOWCASE_PERSON.username}: created`);
    return userId;
  }

  private async ensureOtherPeople(lines: string[]): Promise<Map<string, string>> {
    const ids = new Map<string, string>();
    let created = 0;
    for (const person of [...FRIENDS, ...INCOMING_REQUESTERS, ...OUTGOING_ADDRESSEES, ...BLOCKED_PEOPLE]) {
      let id = await this.users.findUserIdByUsername(person.username);
      if (!id) {
        id = await this.users.createWithUsername(person.username);
        created += 1;
      }
      await this.ensureDisplayName(id, person);
      ids.set(person.username, id);
    }
    lines.push(`people: ${String(created)} created, ${String(ids.size - created)} already there`);
    return ids;
  }

  private async ensureDisplayName(userId: string, person: PlannedPerson): Promise<void> {
    const account = await this.users.getAccount(userId);
    if (account && account.displayName !== person.displayName) {
      await this.users.updateProfile(userId, { displayName: person.displayName });
    }
  }

  /** Predictions go in before the matches change state, because a started match refuses them. */
  private async ensureMatchesAndPredictions(
    showcaseId: string,
    ids: ReadonlyMap<string, string>,
    lines: string[],
  ): Promise<MatchView[]> {
    await this.footballSync.run();
    const already = await this.findMatchesPredictedBy(showcaseId);
    if (already.length > 0) {
      lines.push(`matches and predictions: already there (${String(already.length)} matches predicted)`);
      return already;
    }
    const candidates = await this.listScheduledCandidates();
    const matchIds = assignMatchesToSlots(candidates, MATCH_SLOTS);
    const views = await Promise.all(matchIds.map((id) => this.football.getMatch(id)));
    let predicted = 0;
    for (const [index, slot] of MATCH_SLOTS.entries()) {
      // Only offered matches inside the prediction window take predictions (03 §1.6): bring each one in first.
      await this.predictions.offerMatchByHand(matchIds[index]);
      await this.simulator.reschedule(matchIds[index], new Date(this.clock.now().getTime() + HOUR));
      predicted += await this.submitPredictions(showcaseId, ids, matchIds[index], index);
      await this.moveMatchToItsSlot(matchIds[index], slot);
    }
    const competitions = new Set(views.map((view) => view.competition.code));
    lines.push(
      `matches: ${String(matchIds.length)} in ${String(competitions.size)} competitions (${[...competitions].join(', ')}), ` +
        `${String(predicted)} predictions`,
    );
    return views;
  }

  private async submitPredictions(
    showcaseId: string,
    ids: ReadonlyMap<string, string>,
    matchId: string,
    slotIndex: number,
  ): Promise<number> {
    const submissions: { userId: string; seed: string }[] = [];
    if (showcasePredicts(slotIndex)) submissions.push({ userId: showcaseId, seed: `showcase:${String(slotIndex)}` });
    for (const friend of FRIENDS) {
      const userId = ids.get(friend.username);
      if (userId && friendPredicts(friend.username, slotIndex)) {
        submissions.push({ userId, seed: `${friend.username}:${String(slotIndex)}` });
      }
    }
    for (const { userId, seed } of submissions) {
      const { home, away } = pickScore(seed);
      await this.predictions.submit({ userId, matchId }, [{ type: 'EXACT_SCORE', home, away }]);
    }
    return submissions.length;
  }

  private async moveMatchToItsSlot(matchId: string, slot: MatchSlot): Promise<void> {
    const sim = this.simulator;
    await sim.reschedule(matchId, new Date(this.clock.now().getTime() + slot.hoursFromNow * HOUR));
    if (slot.role === 'POSTPONED') await sim.postpone(matchId);
    if (slot.role === 'FINISHED' || slot.role === 'LIVE') await sim.kickoff(matchId);
    if (slot.role === 'LIVE' && slot.score) await sim.score(matchId, slot.score);
    if (slot.role === 'FINISHED' && slot.score) await sim.finish(matchId, slot.score);
  }

  private async listScheduledCandidates(): Promise<CandidateMatch[]> {
    const from = new Date(this.clock.now().getTime() + 4 * DAY);
    const found: CandidateMatch[] = [];
    let cursor: string | undefined;
    for (let page = 0; page < 6; page++) {
      const result = await this.football.listMatches({ from, status: 'SCHEDULED' }, { limit: 100, cursor });
      found.push(...result.items.map((m) => ({ id: m.id, competitionId: m.competition.id, kickoffAt: m.kickoffAt })));
      if (!result.nextCursor) break;
      cursor = result.nextCursor;
    }
    return found;
  }

  /** The matches the showcase account has a prediction on, around today (where a previous run put them). */
  private async findMatchesPredictedBy(userId: string): Promise<MatchView[]> {
    const now = this.clock.now().getTime();
    const predicted: MatchView[] = [];
    let cursor: string | undefined;
    do {
      const page = await this.football.listMatches(
        { from: new Date(now - 10 * DAY), to: new Date(now + 10 * DAY) },
        { limit: 100, cursor },
      );
      for (const match of page.items) {
        if (await this.hasPrediction(userId, match.id)) predicted.push(match);
      }
      cursor = page.nextCursor ?? undefined;
    } while (cursor);
    return predicted;
  }

  private async hasPrediction(userId: string, matchId: string): Promise<boolean> {
    try {
      await this.predictionQuery.getOwn({ userId, matchId });
      return true;
    } catch (error) {
      if (error instanceof DomainError && error.kind === 'NOT_FOUND') return false;
      throw error;
    }
  }

  private async ensureFriendships(
    showcaseId: string,
    ids: ReadonlyMap<string, string>,
    lines: string[],
  ): Promise<void> {
    const idOf = (person: PlannedPerson): string => ids.get(person.username) as string;
    let newFriends = 0;
    for (const friend of FRIENDS) {
      if (await this.socialQuery.areFriends(showcaseId, idOf(friend))) continue;
      const { request } = await this.social.sendFriendRequest(idOf(friend), showcaseId);
      await this.social.acceptFriendRequest(request.id, showcaseId);
      newFriends += 1;
    }
    for (const requester of INCOMING_REQUESTERS) await this.social.sendFriendRequest(idOf(requester), showcaseId);
    for (const addressee of OUTGOING_ADDRESSEES) await this.social.sendFriendRequest(showcaseId, idOf(addressee));
    for (const blocked of BLOCKED_PEOPLE) await this.social.blockUser(showcaseId, idOf(blocked));
    lines.push(
      `friends: ${String(FRIENDS.length)} (${String(newFriends)} new), ${String(INCOMING_REQUESTERS.length)} incoming ` +
        `and ${String(OUTGOING_ADDRESSEES.length)} outgoing requests, ${String(BLOCKED_PEOPLE.length)} blocked`,
    );
  }

  private async ensureFavouriteTeam(showcaseId: string, matches: readonly MatchView[], lines: string[]): Promise<void> {
    const account = await this.users.getAccount(showcaseId);
    if (account?.favouriteTeamId || matches.length === 0) return;
    await this.users.updateProfile(showcaseId, { favouriteTeamId: matches[0].homeTeam.id });
    lines.push(`favourite team: ${matches[0].homeTeam.names.en}`);
  }
}
