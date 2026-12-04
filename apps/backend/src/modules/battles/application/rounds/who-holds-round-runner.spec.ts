import type {
  AnswerCatalogQuery,
  AnswerChecker,
  CompleteRadarProfile,
  EngineContent,
  LinkGraphQuery,
  PlayerFactsQuery,
  PressCardView,
  PressFactsIndex,
  RadarProfilesIndex,
} from '@modules/question-bank';
import { SeededRandom } from '../../domain/random-source';
import type { WhoHoldsGameSettings } from '../battle-settings';
import type { LiveParticipant } from '../live-participant';
import type { RoundHost, ViewerData } from './round-runner';
import { WhoHoldsRoundRunner } from './who-holds-round-runner';

const T0 = new Date('2026-12-04T15:00:00.000Z');

const settings: WhoHoldsGameSettings = {
  enabled: true,
  roomsOnly: true,
  playsAlone: true,
  roundCount: 1,
  firstMover: 'NONE',
  players: { min: 3, max: 8 },
  contentGameType: 'RADAR',
  pickMs: 60_000,
  chooseMs: 8_000,
  repickMs: 20_000,
  flipMs: 5_000,
  survivalGraceMs: 5_000,
  wrongLockMs: 4_000,
  maxMatchMs: 1_800_000,
  points: { rightGuess: 3, survived: 2 },
  starAt: 15,
  showWrongGuesses: false,
  conditions: {
    kinds: ['club', 'league', 'origin:country', 'honour'],
    minPlayersPerPair: 3,
    maxDrawTries: 200,
    honourLabels: {
      'honour:world-cup-champion': { ar: 'كسب كأس العالم', en: 'Won the World Cup' },
      'honour:ucl-winner': { ar: 'كسب دوري أبطال أوروبا', en: 'Won the Champions League' },
      'honour:ballon-dor': { ar: 'كسب الكرة الذهبية', en: "Won the Ballon d'Or" },
    },
  },
  selection: { difficulties: null, followsRoomLevel: false },
};

function makeParticipants(): LiveParticipant[] {
  return ['P1', 'P2', 'P3'].map((id, seat) => ({
    id,
    kind: 'HUMAN',
    userId: `user-${id}`,
    locale: 'en',
    seat,
    user: { id: `user-${id}`, displayName: id, username: id.toLowerCase(), avatarUrl: null },
    bot: null,
    ready: true,
    activeSocketId: `sock-${id}`,
    connected: true,
    forfeited: false,
  }));
}

describe('WhoHoldsRoundRunner hidden-information boundary', () => {
  it('never leaks hidden entity ids, face-down values, or hidden condition labels to non-owners', async () => {
    let now = T0;
    const participants = makeParticipants();

    // Build 12 distinct players with unique nation names & unique birth years so any leak is immediately detectable.
    const countries = new Map<string, { en: string; ar: string }>();
    const playerNames = new Map<string, { en: string; ar: string }>();
    const profiles: CompleteRadarProfile[] = [];
    const factsOfPlayer = new Map<string, Map<string, { en: string; ar: string }>>();

    const pressCards: PressCardView[] = [
      { cardId: 'club:alpha', group: 'CLUB', parentCardId: null, labels: { en: 'SECRET_CLUB_ALPHA', ar: 'نادي ألفا' } },
      { cardId: 'club:beta', group: 'CLUB', parentCardId: null, labels: { en: 'SECRET_CLUB_BETA', ar: 'نادي بيتا' } },
      {
        cardId: 'league:one',
        group: 'LEAGUE',
        parentCardId: null,
        labels: { en: 'SECRET_LEAGUE_ONE', ar: 'دوري واحد' },
      },
      {
        cardId: 'league:two',
        group: 'LEAGUE',
        parentCardId: null,
        labels: { en: 'SECRET_LEAGUE_TWO', ar: 'دوري اتنين' },
      },
    ];

    for (let i = 1; i <= 12; i += 1) {
      const entityId = `secret-entity-id-${String(i)}`;
      const nationId = `country-id-${String(i)}`;
      countries.set(nationId, { en: `UniqueNation_${String(i)}`, ar: `بلد_${String(i)}` });
      playerNames.set(entityId, { en: `UniquePlayer_${String(i)}`, ar: `لاعب_${String(i)}` });
      profiles.push({
        entityId,
        popularity: 100 - i,
        eligible: true,
        nationEntityId: nationId,
        continent: 'europe',
        line: (['GK', 'DEF', 'MID', 'FWD'] as const)[i % 4],
        bornYear: 1961 + i * 3, // unique per player
        uclTitles: (i % 5) + 1,
        worldCupStatus: i % 2 === 0 ? 'CHAMPION' : 'PLAYED',
        ballonDor: i <= 6 ? 1 : 0,
        topics: [],
      });
      const cards = new Map<string, { en: string; ar: string }>();
      cards.set(i <= 6 ? 'club:alpha' : 'club:beta', { en: 'ok', ar: 'ok' });
      cards.set(i % 2 === 0 ? 'league:one' : 'league:two', { en: 'ok', ar: 'ok' });
      factsOfPlayer.set(entityId, cards);
    }

    const byEntityId = new Map(profiles.map((p) => [p.entityId, p]));
    const radarIndex: RadarProfilesIndex = {
      version: 'v1',
      byEntityId,
      eligible: profiles,
      eligibleByTopic: new Map(),
      candidates: [],
    };
    const pressIndex: PressFactsIndex = {
      version: 'v1',
      cards: new Map(pressCards.map((c) => [c.cardId, c])),
      eligiblePlayers: profiles.map((p) => ({ entityId: p.entityId, popularity: p.popularity })),
      eligibleMaskOfCard: new Map(),
      factsOfPlayer,
    };

    // Captured traffic per viewer
    const receivedBy: Record<string, { type: string; data: Record<string, unknown> }[]> = {
      P1: [],
      P2: [],
      P3: [],
    };
    const scheduled = new Map<string, { at: Date; task: () => Promise<void> }>();
    const warnings: string[] = [];

    const playerFacts = {
      loadRadarProfilesIndex: () => Promise.resolve(radarIndex),
      loadPressFactsIndex: () => Promise.resolve(pressIndex),
      judgeRadarGuess: (_idx: RadarProfilesIndex, text: string) => {
        const match = profiles.find((p) => playerNames.get(p.entityId)?.en === text || p.entityId === text);
        if (!text.trim()) return Promise.resolve({ verdict: 'EMPTY' as const });
        if (match) return Promise.resolve({ verdict: 'PLAYER' as const, profile: match, match: 'EXACT' as const });
        return Promise.resolve({ verdict: 'UNKNOWN_PLAYER' as const });
      },
    } as unknown as PlayerFactsQuery;

    const catalog = {
      findEntitiesByIds: (ids: string[]) =>
        Promise.resolve(
          ids.flatMap((id) => {
            const names = playerNames.get(id) ?? countries.get(id);
            return names ? [{ id, names }] : [];
          }),
        ),
    } as unknown as AnswerCatalogQuery;

    const host: RoundHost = {
      gameType: 'WHO_HOLDS',
      firstMoverId: null,
      carryOver: undefined,
      random: new SeededRandom(123),
      checker: {} as AnswerChecker,
      catalog,
      linkGraph: {} as LinkGraphQuery,
      playerFacts,
      answerRules: { maxLength: 60, typoTolerance: [{ fromLetters: 0, edits: 0 }], singleWordMaxSharedBy: 15 },
      now: () => now,
      participants: () => participants,
      activeParticipantIds: () => participants.map((p) => p.id),
      roomHostParticipantId: () => 'P1',
      emit: (type: string, dataFor: ViewerData) => {
        for (const viewer of participants) receivedBy[viewer.id].push({ type, data: dataFor(viewer) });
        return Promise.resolve();
      },
      emitTo: (participantId: string, type: string, dataFor: ViewerData) => {
        const viewer = participants.find((p) => p.id === participantId);
        if (viewer) receivedBy[viewer.id].push({ type, data: dataFor(viewer) });
        return Promise.resolve();
      },
      warn: (message: string) => warnings.push(message),
      schedule: (key: string, at: Date, task: () => Promise<void>) => {
        scheduled.set(key, { at, task });
      },
      cancel: (key: string) => {
        scheduled.delete(key);
      },
      recordAction: () => Promise.resolve(),
      endRound: () => Promise.resolve(),
    };

    const content: EngineContent = {
      contentId: 'radar-pool-1',
      gameType: 'RADAR',
      answerKind: 'PLAYER',
      difficulty: 2,
      body: { gameType: 'RADAR', poolTopic: null },
      acceptedAnswers: [],
    };

    const runner = new WhoHoldsRoundRunner(1, content, settings, 300, host);
    await runner.start();

    // Each seat received ONLY its own whoHolds:conditions
    for (const id of ['P1', 'P2', 'P3']) {
      expect(receivedBy[id].filter((e) => e.type === 'whoHolds:conditions')).toHaveLength(1);
    }

    // Pick a fitting player for each seat and choose condition 0
    const chosenEntityBySeat: Record<string, CompleteRadarProfile> = {};
    const hiddenLabelBySeat: Record<string, string> = {};
    const used = new Set<string>();
    const acksBy: Record<string, unknown[]> = { P1: [], P2: [], P3: [] };

    for (const id of ['P1', 'P2', 'P3']) {
      const condEvent = receivedBy[id].find((e) => e.type === 'whoHolds:conditions')!;
      const conds = condEvent.data['conditions'] as { id: string; label: string }[];
      const fitting = profiles.find((p) => {
        if (used.has(p.entityId)) return false;
        return conds.every((c) => {
          if (c.id === 'honour:ballon-dor') return p.ballonDor >= 1;
          if (c.id === 'honour:ucl-winner') return p.uclTitles >= 1;
          if (c.id === 'honour:world-cup-champion') return p.worldCupStatus === 'CHAMPION';
          return factsOfPlayer.get(p.entityId)?.has(c.id) ?? false;
        });
      })!;
      used.add(fitting.entityId);
      chosenEntityBySeat[id] = fitting;
      hiddenLabelBySeat[id] = conds[1].label;

      now = new Date(now.getTime() + 500);
      acksBy[id].push(await runner.handleCommand(id, { type: 'WHO_HOLDS_PICK', text: fitting.entityId }));
      now = new Date(now.getTime() + 500);
      acksBy[id].push(await runner.handleCommand(id, { type: 'WHO_HOLDS_SHOW', condition: 0 }));
    }

    // Now PLAYING! Let 2 flips happen and perform 1 wrong guess by P1 on P2.
    now = new Date(now.getTime() + 5_000);
    await scheduled.get('rules:flip')?.task();
    now = new Date(now.getTime() + 5_000);
    await scheduled.get('rules:flip')?.task();

    const p2Snapshot = runner.snapshotFor(participants[0]); // P1's snapshot!
    const p2PublicCard = (
      p2Snapshot['cards'] as { participantId: string; cardNo: number; tiles: { axis: string; open: boolean }[] }[]
    ).find((c) => c.participantId === 'P2')!;
    const wrongEntity = profiles.find((p) => p.entityId !== chosenEntityBySeat.P2.entityId)!;
    acksBy.P1.push(
      await runner.handleCommand('P1', {
        type: 'WHO_HOLDS_GUESS',
        targetId: 'P2',
        cardNo: p2PublicCard.cardNo,
        text: wrongEntity.entityId,
      }),
    );

    // Check EVERY viewer's serialized stream (events + acks + snapshot) against EVERY OTHER player's hidden card!
    for (const viewer of participants) {
      const snapshot = runner.snapshotFor(viewer);
      const serialized = JSON.stringify({
        events: receivedBy[viewer.id],
        acks: acksBy[viewer.id],
        snapshot,
      });

      for (const owner of participants) {
        if (owner.id === viewer.id) continue;
        const secret = chosenEntityBySeat[owner.id];
        // Never leak the card's entityId or player name
        expect(serialized).not.toContain(secret.entityId);
        expect(serialized).not.toContain(playerNames.get(secret.entityId)!.en);

        // Determine which tiles of `owner` have flipped open so far
        const publicCard = (
          snapshot['cards'] as { participantId: string; tiles: { axis: string; open: boolean }[] }[]
        ).find((c) => c.participantId === owner.id)!;
        const isOpen = (axis: string) => publicCard.tiles.find((t) => t.axis === axis)?.open === true;

        // If NATION tile is still face-down, its unique country name must not appear anywhere in viewer's traffic
        if (!isOpen('NATION')) {
          expect(serialized).not.toContain(countries.get(secret.nationEntityId)!.en);
        }
        // If BORN tile is still face-down, its unique birth year must not appear anywhere in viewer's traffic
        if (!isOpen('BORN')) {
          expect(serialized).not.toContain(String(secret.bornYear));
        }
        // If SECOND_CONDITION tile is still face-down AND viewer doesn't have the same label as their own/another shown condition
        const shownLabels = (snapshot['cards'] as { shown: { label: string } }[]).map((c) => c.shown.label);
        const viewerHidden = hiddenLabelBySeat[viewer.id];
        const ownerHidden = hiddenLabelBySeat[owner.id];
        if (!isOpen('SECOND_CONDITION') && !shownLabels.includes(ownerHidden) && viewerHidden !== ownerHidden) {
          expect(serialized).not.toContain(ownerHidden);
        }
      }
    }

    // Wrong guess text/entity must not appear in P2 or P3's whoHolds:missed event
    for (const otherId of ['P2', 'P3']) {
      const missed = receivedBy[otherId].filter((e) => e.type === 'whoHolds:missed');
      expect(missed).toHaveLength(1);
      expect(Object.keys(missed[0].data).sort()).toEqual(['cardNo', 'guesserId', 'participantId', 'roundNo']);
    }

    // Warnings (if any) never contain any player entity id
    for (const warning of warnings) {
      for (const p of profiles) expect(warning).not.toContain(p.entityId);
    }
  });
});
