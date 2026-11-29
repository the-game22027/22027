import {
  buildPressFactsIndex,
  checkCardsOfPlayer,
  listPlayersFittingCards,
  type PressCardView,
  type StoredPlayerFact,
} from './press-facts-index';

const CARDS: PressCardView[] = [
  { cardId: 'club:Q8682', group: 'CLUB', parentCardId: null, labels: { en: 'Played for Real Madrid' } },
  { cardId: 'honour:world-cup', group: 'HONOUR', parentCardId: null, labels: { en: 'Won the World Cup' } },
  { cardId: 'pos:GK', group: 'POSITION', parentCardId: null, labels: { en: 'Goalkeeper' } },
];
const fact = (entityId: string, popularity: number, cardId: string, eligible = true): StoredPlayerFact => ({
  entityId,
  popularity,
  eligible,
  cardId,
  evidence: { en: `${entityId} ${cardId}` },
});
const FACTS = [
  fact('casillas', 200, 'club:Q8682'),
  fact('casillas', 200, 'honour:world-cup'),
  fact('casillas', 200, 'pos:GK'),
  fact('ronaldo', 400, 'club:Q8682'),
  fact('ramos', 300, 'club:Q8682'),
  fact('ramos', 300, 'honour:world-cup'),
  fact('nobody', 5, 'club:Q8682', false),
  fact('nobody', 5, 'honour:world-cup', false),
];
const index = buildPressFactsIndex('batch-1', CARDS, FACTS);

describe('buildPressFactsIndex', () => {
  it('ranks eligible players best known first, one bit each, and leaves the others out of the masks', () => {
    expect(index.eligiblePlayers.map((player) => player.entityId)).toEqual(['ronaldo', 'ramos', 'casillas']);
    expect([...(index.eligibleMaskOfCard.get('club:Q8682') ?? [])]).toEqual([0b111]);
    expect([...(index.eligibleMaskOfCard.get('honour:world-cup') ?? [])]).toEqual([0b110]);
    expect([...(index.eligibleMaskOfCard.get('pos:GK') ?? [])]).toEqual([0b100]);
  });

  it('still lets a less known player who fits win a proof', () => {
    expect(listPlayersFittingCards(index, ['club:Q8682', 'honour:world-cup']).sort()).toEqual([
      'casillas',
      'nobody',
      'ramos',
    ]);
  });

  it('checks every card of a stack for one player, with the evidence of each fitting card', () => {
    expect(checkCardsOfPlayer(index, 'ramos', ['club:Q8682', 'pos:GK'])).toEqual([
      { cardId: 'club:Q8682', fits: true, evidence: { en: 'ramos club:Q8682' } },
      { cardId: 'pos:GK', fits: false, evidence: null },
    ]);
    expect(checkCardsOfPlayer(index, 'unknown', ['club:Q8682'])).toEqual([
      { cardId: 'club:Q8682', fits: false, evidence: null },
    ]);
  });

  it('gives every card a mask, also one nobody eligible fits', () => {
    const empty = buildPressFactsIndex('batch-2', CARDS, [fact('nobody', 5, 'pos:GK', false)]);
    expect(empty.eligiblePlayers).toEqual([]);
    expect(empty.eligibleMaskOfCard.get('pos:GK')).toHaveLength(0);
  });
});
