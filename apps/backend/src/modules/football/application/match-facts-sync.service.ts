import { Inject, Injectable, Logger } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AppConfig } from '@shared/infrastructure/config';
import { OutboxWriter } from '@shared/infrastructure/outbox';
import { CLOCK, type Clock } from '@shared/kernel';
import { ApplyProviderMatchUpdate } from './apply-provider-match-update';
import {
  FOOTBALL_DATA_PROVIDER,
  type FootballDataProvider,
  type ProviderMatchFacts,
} from './ports/football-data-provider';
import { FOOTBALL_REFERENCE_REPOSITORY, type FootballReferenceRepository } from './ports/football-reference-repository';
import {
  MATCH_FACTS_REPOSITORY,
  type MatchFactsRepository,
  type MatchFactsToStore,
  type MatchNeedingFacts,
} from './ports/match-facts-repository';

const MINUTE = 60 * 1000;
const HOUR = 60 * MINUTE;
/** A scheduled match whose kickoff passed this long ago without a status change still gets asked. */
const STALE_SCHEDULED_HOURS = 3;
/** A finished match is asked for its last facts only within this time after its end. */
const FINISHED_FACTS_HOURS = 24;

export interface FactsSyncStats {
  readonly asked: number;
  readonly stored: number;
  readonly failed: number;
}

/**
 * The live sync (09-match-details.md §4): for matches that are live, about to start or just finished, ask the
 * provider for facts, apply the fixture it sent, and store lineups, ratings, events and stats.
 */
@Injectable()
export class MatchFactsSyncService {
  private readonly logger = new Logger(MatchFactsSyncService.name);

  constructor(
    @Inject(FOOTBALL_DATA_PROVIDER) private readonly provider: FootballDataProvider,
    @Inject(FOOTBALL_REFERENCE_REPOSITORY) private readonly reference: FootballReferenceRepository,
    @Inject(MATCH_FACTS_REPOSITORY) private readonly facts: MatchFactsRepository,
    private readonly matches: ApplyProviderMatchUpdate,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly config: AppConfig,
    private readonly outbox: OutboxWriter,
  ) {}

  async run(): Promise<FactsSyncStats> {
    const now = this.clock.now().getTime();
    const due = await this.facts.listMatchesNeedingFacts(this.provider.name, {
      lineupsFrom: new Date(now + this.config.footballSync.lineupWindowMinutes * MINUTE),
      staleScheduledFrom: new Date(now - STALE_SCHEDULED_HOURS * HOUR),
      finishedFrom: new Date(now - FINISHED_FACTS_HOURS * HOUR),
    });
    let stored = 0;
    let failed = 0;
    for (const match of due) {
      try {
        if (await this.syncOne(match)) stored += 1;
      } catch (error) {
        failed += 1;
        const message = error instanceof Error ? error.message : String(error);
        this.logger.warn(`Skipping facts of match ${match.matchId}: ${message}`);
      }
    }
    return { asked: due.length, stored, failed };
  }

  private async syncOne(match: MatchNeedingFacts): Promise<boolean> {
    const facts = await this.provider.getMatchFacts(match.providerMatchId);
    const isFinished = (facts?.match?.status ?? match.status) === 'FINISHED';
    if (facts === null) {
      // No facts from this provider: mark a finished match done so it is not asked again.
      if (isFinished) await this.storeFacts(match.matchId, emptyFacts(this.clock.now()));
      return false;
    }
    if (facts.match) {
      await this.matches.apply({ ...facts.match, provider: this.provider.name, refs: match.refs });
    }
    await this.storeFacts(match.matchId, await this.toStored(match, facts, isFinished));
    return true;
  }

  /** Stores the facts and, the first time they are final, announces it so the Man of the Match picks get scored. */
  @Transactional()
  private async storeFacts(matchId: string, facts: MatchFactsToStore): Promise<void> {
    const { becameFinal } = await this.facts.saveMatchFacts(matchId, facts);
    if (!becameFinal) return;
    await this.outbox.write({
      type: 'MatchFinalFactsStored',
      version: 1,
      aggregateType: 'match',
      aggregateId: matchId,
      payload: { matchId },
    });
  }

  private async toStored(
    match: MatchNeedingFacts,
    facts: ProviderMatchFacts,
    isFinished: boolean,
  ): Promise<MatchFactsToStore> {
    const teamIdByRef = new Map<string, string>();
    if (match.homeTeamRef) teamIdByRef.set(match.homeTeamRef, match.refs.homeTeamId);
    if (match.awayTeamRef) teamIdByRef.set(match.awayTeamRef, match.refs.awayTeamId);
    const playerIdByRef = await this.reference.ensurePlayers(
      this.provider.name,
      facts.lineups.flatMap((lineup) => lineup.players.map((entry) => entry.player)),
    );
    const withTeam = <T extends { readonly teamRef: string }>(items: readonly T[]) =>
      items.flatMap((item) => {
        const teamId = teamIdByRef.get(item.teamRef);
        return teamId ? [{ item, teamId }] : [];
      });
    return {
      venue: facts.venue,
      liveMinute: facts.minute,
      finalAt: isFinished ? this.clock.now() : null,
      lineups: withTeam(facts.lineups).map(({ item, teamId }) => ({ teamId, formation: item.formation })),
      players: withTeam(facts.lineups).flatMap(({ item, teamId }) =>
        item.players.flatMap((entry) => {
          const playerId = playerIdByRef.get(entry.player.ref);
          if (!playerId) return [];
          return [
            {
              playerId,
              teamId,
              role: entry.role,
              shirtNumber: entry.shirtNumber,
              position: entry.player.position,
              gridRow: entry.gridRow,
              gridColumn: entry.gridColumn,
              rating: entry.rating,
            },
          ];
        }),
      ),
      events: withTeam(facts.events).map(({ item: { teamRef: _teamRef, ...event }, teamId }) => ({ ...event, teamId })),
      teamStats: withTeam(facts.teamStats).map(({ item, teamId }) => ({ teamId, key: item.key, value: item.value })),
    };
  }
}

function emptyFacts(finalAt: Date): MatchFactsToStore {
  return { venue: null, liveMinute: null, finalAt, lineups: [], players: [], events: [], teamStats: [] };
}
