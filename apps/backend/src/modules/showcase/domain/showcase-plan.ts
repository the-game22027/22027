/**
 * What the showcase account's world looks like (UI overhaul F16): who it knows, which matches exist
 * around today and who predicted what. Plain data and pure functions, so the plan is unit-tested
 * without a database. Everything here is development data, never reviewed content.
 */

export const SHOWCASE_USERNAME = 'showcase';

export interface PlannedPerson {
  readonly username: string;
  readonly displayName: string;
}

export const SHOWCASE_PERSON: PlannedPerson = { username: SHOWCASE_USERNAME, displayName: 'نجم العرض' };

/** Friends from the start: they asked to be friends and the showcase account accepted. Arabic and English names. */
export const FRIENDS: readonly PlannedPerson[] = [
  { username: 'karim_samy', displayName: 'كريم سامي' },
  { username: 'youssef_adel', displayName: 'يوسف عادل' },
  { username: 'mona_hassan', displayName: 'منى حسن' },
  { username: 'omar_fathy', displayName: 'عمر فتحي' },
  { username: 'sara_ali', displayName: 'Sara Ali' },
  { username: 'ahmed_zaki', displayName: 'Ahmed Zaki' },
  { username: 'nour_khaled', displayName: 'نور خالد' },
  { username: 'mazen_tarek', displayName: 'Mazen Tarek' },
];

/** Asked the showcase account to be friends; the request is still waiting. */
export const INCOMING_REQUESTERS: readonly PlannedPerson[] = [
  { username: 'hana_mostafa', displayName: 'هنا مصطفى' },
  { username: 'ali_ibrahim', displayName: 'Ali Ibrahim' },
  { username: 'salma_reda', displayName: 'سلمى رضا' },
];

/** The showcase account asked them; they have not answered. */
export const OUTGOING_ADDRESSEES: readonly PlannedPerson[] = [
  { username: 'tamer_gamal', displayName: 'تامر جمال' },
  { username: 'laila_nabil', displayName: 'Laila Nabil' },
];

export const BLOCKED_PEOPLE: readonly PlannedPerson[] = [{ username: 'blocked_user', displayName: 'مستخدم محظور' }];

export const ALL_OTHER_PEOPLE: readonly PlannedPerson[] = [
  ...FRIENDS,
  ...INCOMING_REQUESTERS,
  ...OUTGOING_ADDRESSEES,
  ...BLOCKED_PEOPLE,
];

export type MatchRole = 'FINISHED' | 'LIVE' | 'UPCOMING' | 'POSTPONED';

export interface MatchSlot {
  readonly role: MatchRole;
  /** The kickoff, counted from the moment the seed runs (negative: in the past). */
  readonly hoursFromNow: number;
  /** The final score (FINISHED) or the score right now (LIVE). */
  readonly score: { readonly home: number; readonly away: number } | null;
}

/** Yesterday, today and the next three days: finished, live, upcoming and one postponed match. */
export const MATCH_SLOTS: readonly MatchSlot[] = [
  { role: 'FINISHED', hoursFromNow: -30, score: { home: 2, away: 1 } },
  { role: 'FINISHED', hoursFromNow: -26, score: { home: 0, away: 0 } },
  { role: 'FINISHED', hoursFromNow: -6, score: { home: 3, away: 1 } },
  { role: 'LIVE', hoursFromNow: -0.8, score: { home: 1, away: 1 } },
  { role: 'UPCOMING', hoursFromNow: 3, score: null },
  { role: 'UPCOMING', hoursFromNow: 6, score: null },
  { role: 'UPCOMING', hoursFromNow: 26, score: null },
  { role: 'UPCOMING', hoursFromNow: 30, score: null },
  { role: 'POSTPONED', hoursFromNow: 40, score: null },
  { role: 'UPCOMING', hoursFromNow: 50, score: null },
  { role: 'UPCOMING', hoursFromNow: 54, score: null },
  { role: 'UPCOMING', hoursFromNow: 74, score: null },
  { role: 'UPCOMING', hoursFromNow: 78, score: null },
  { role: 'FINISHED', hoursFromNow: -3, score: { home: 2, away: 2 } },
];

export const MIN_COMPETITIONS = 3;
export const MAX_COMPETITIONS = 4;

export interface CandidateMatch {
  readonly id: string;
  readonly competitionId: string;
  readonly kickoffAt: Date;
}

/**
 * Spreads the slots over 3 or 4 competitions: the competitions that have enough scheduled matches
 * (in order of their first match), slot `i` going to competition `i % count`. The same candidates always give
 * the same pick. Throws when there is no way to fill every slot.
 */
export function assignMatchesToSlots(candidates: readonly CandidateMatch[], slots: readonly MatchSlot[]): string[] {
  const byCompetition = new Map<string, CandidateMatch[]>();
  for (const match of [...candidates].sort(
    (a, b) => a.kickoffAt.getTime() - b.kickoffAt.getTime() || a.id.localeCompare(b.id),
  )) {
    byCompetition.set(match.competitionId, [...(byCompetition.get(match.competitionId) ?? []), match]);
  }
  const needed = Math.ceil(slots.length / MAX_COMPETITIONS);
  const competitions = [...byCompetition.values()].filter((matches) => matches.length >= needed);
  if (competitions.length < MIN_COMPETITIONS) {
    throw new Error(
      `The showcase needs matches in at least ${String(MIN_COMPETITIONS)} competitions with ${String(needed)} scheduled ` +
        `matches each; found ${String(competitions.length)}. Run the football sync first.`,
    );
  }
  const used = competitions.slice(0, MAX_COMPETITIONS);
  const taken = used.map(() => 0);
  return slots.map((_, index) => {
    const lane = index % used.length;
    const next = used[lane][taken[lane]];
    if (!next) throw new Error('Not enough scheduled matches to fill the showcase slots.');
    taken[lane] += 1;
    return next.id;
  });
}

function hashOf(text: string): number {
  let hash = 2166136261;
  for (const char of text) hash = Math.imul(hash ^ char.charCodeAt(0), 16777619) >>> 0;
  return hash;
}

export interface PlannedScore {
  readonly home: number;
  readonly away: number;
}

/** A believable score (0 to 3 goals a side) that depends only on its seed. */
export function pickScore(seed: string): PlannedScore {
  const hash = hashOf(seed);
  return { home: hash % 4, away: Math.floor(hash / 7) % 4 };
}

/** The showcase account predicts every match but one finished match (so one card shows "no prediction"). */
export function showcasePredicts(slotIndex: number): boolean {
  return slotIndex !== 1;
}

/** A friend predicts about 7 matches in 10. */
export function friendPredicts(friendUsername: string, slotIndex: number): boolean {
  return hashOf(`${friendUsername}:${String(slotIndex)}`) % 10 < 7;
}
