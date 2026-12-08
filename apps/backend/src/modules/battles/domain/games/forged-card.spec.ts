import {
  applyLieToCard,
  findForgeableSlot,
  findLieRule,
  isCaptainStarterSlot,
  listForgeableSlots,
  listLegalLies,
  type MatchCard,
} from './forged-card';
import { finalCard } from './forged-card.fixtures';

describe('the forgeable slots of a card (08 §26.2)', () => {
  it('lists each goal, each non-captain starter and both captains, never an own goal', () => {
    const ids = listForgeableSlots(finalCard()).map((slot) => slot.slotId);
    expect(ids).toEqual(expect.arrayContaining(['SC', 'G0S', 'G1S', 'H1', 'A3', 'HC', 'AC']));
    expect(ids).not.toContain('G1A');
    expect(ids).not.toContain('G2S');
    expect(ids).not.toContain('H0');
  });

  it('forges the score through its own slot: a home-away text, no list of legal lies', () => {
    const slot = findForgeableSlot(finalCard(), 'SC');
    expect(slot).toMatchObject({ part: 'GOALS', truthId: '0-2' });
    if (!slot) throw new Error('no score slot');
    expect(listLegalLies(finalCard(), slot)).toEqual([]);
    expect(applyLieToCard(finalCard(), slot, '3-2').score).toEqual({ home: 3, away: 2 });
    expect(finalCard().score).toEqual({ home: 0, away: 2 });
  });

  it('knows the captain starter slot cannot be swapped', () => {
    expect(isCaptainStarterSlot(finalCard(), 'H0')).toBe(true);
    expect(isCaptainStarterSlot(finalCard(), 'H1')).toBe(false);
  });
});

describe('legal lies (08 §26.3 step 2)', () => {
  const slot = (id: string) => {
    const found = findForgeableSlot(finalCard(), id);
    if (!found) throw new Error(`no slot ${id}`);
    return found;
  };

  it('takes a goal lie from the goal team squad (including unshown starters), never the truth', () => {
    expect(findLieRule(slot('G1S'))).toEqual({ squad: 'SQUAD', side: 'AWAY', notIds: ['aBench'] });
    const lies = listLegalLies(finalCard(), slot('G1S'));
    expect(lies).not.toContain('aBench');
    expect(lies).toContain('a1');
    expect(lies).toContain('aOther');
    expect(lies).not.toContain('h2');
  });

  it('takes a starter lie from the bench of that team only (never an unshown starter)', () => {
    expect(listLegalLies(finalCard(), slot('H2'))).toEqual(['hBench', 'hBench2']);
  });

  it('takes a captain lie from the other shown starters of that team', () => {
    const lies = listLegalLies(finalCard(), slot('HC'));
    expect(lies).toHaveLength(3);
    expect(lies).not.toContain('h0');
    expect(lies).not.toContain('hOther');
  });
});

describe('the card the investigator sees', () => {
  const lieOn = (id: string, lieId: string) => {
    const slot = findForgeableSlot(finalCard(), id);
    if (!slot) throw new Error(`no slot ${id}`);
    return applyLieToCard(finalCard(), slot, lieId);
  };

  it('changes exactly one goal name', () => {
    const forged = lieOn('G1S', 'aOther');
    expect(forged.goals[1]?.scorerId).toBe('aOther');
    expect(forged.goals[0]).toEqual(finalCard().goals[0]);
    expect(forged.lineups).toEqual(finalCard().lineups);
  });

  it('swaps a starter with the bench player, so the lie is never in two places', () => {
    const forged = lieOn('H2', 'hBench');
    expect(forged.lineups.HOME.starters[2]?.playerId).toBe('hBench');
    expect(forged.lineups.HOME.benchIds).toEqual(['h2', 'hBench2']);
  });

  it('moves the armband for a captain lie', () => {
    const forged = lieOn('HC', 'h2');
    expect(forged.lineups.HOME.starters.filter((s) => s.captain).map((s) => s.playerId)).toEqual(['h2']);
  });

  it('never changes the true card', () => {
    const card = finalCard();
    const slot = findForgeableSlot(card, 'G0S');
    if (!slot) throw new Error('no slot');
    applyLieToCard(card, slot, 'a3');
    expect(card).toEqual(finalCard());
  });
});

describe('a swapped starter stays in his line (08 §26.3)', () => {
  const lined = (): MatchCard => {
    const card = finalCard();
    const lines = ['GK', 'DEF', 'MID', 'FWD'];
    card.lineups.HOME.starters = card.lineups.HOME.starters.map((starter, index) => ({
      ...starter,
      line: lines[index],
    }));
    card.lineups.HOME.benchLines = ['FWD', 'DEF'];
    return card;
  };

  it('offers only the bench players of the starter line', () => {
    const defender = findForgeableSlot(lined(), 'H1');
    const forward = findForgeableSlot(lined(), 'H3');
    if (!defender || !forward) throw new Error('no starter slot');
    expect(listLegalLies(lined(), defender)).toEqual(['hBench2']);
    expect(listLegalLies(lined(), forward)).toEqual(['hBench']);
  });

  it('never shuts out a bench player whose line is unknown', () => {
    const card = lined();
    card.lineups.HOME.benchLines = [null, 'DEF'];
    const forward = findForgeableSlot(card, 'H3');
    if (!forward) throw new Error('no starter slot');
    expect(listLegalLies(card, forward)).toEqual(['hBench']);
  });

  it('keeps the whole bench for a card without lines (an older bundle)', () => {
    const slot = findForgeableSlot(finalCard(), 'H1');
    if (!slot) throw new Error('no starter slot');
    expect(listLegalLies(finalCard(), slot)).toEqual(['hBench', 'hBench2']);
  });
});
