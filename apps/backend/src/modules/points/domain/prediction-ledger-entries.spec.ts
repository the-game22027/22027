import { listLedgerEntriesOfPredictions, type ScoredPredictionPoints } from './prediction-ledger-entries';

const scored = (overrides: Partial<ScoredPredictionPoints> = {}): ScoredPredictionPoints => ({
  predictionId: 'prediction',
  userId: 'user',
  matchId: 'match',
  ruleSetId: 'rule-set',
  matchResultVersion: 2,
  matchEndedAt: new Date('2026-12-12T21:50:00Z'),
  tier: 'EXACT_SCORE',
  isDouble: false,
  scorePoints: 10,
  motmPoints: null,
  ...overrides,
});

describe('listLedgerEntriesOfPredictions', () => {
  it('writes the score part at the match end, keyed by the result version', () => {
    expect(listLedgerEntriesOfPredictions([scored()])).toEqual([
      {
        userId: 'user',
        category: 'PREDICTION',
        sourceType: 'PREDICTION_SCORE',
        sourceId: 'prediction',
        sourceRevision: 2,
        ruleSetId: 'rule-set',
        points: 10,
        occurredAt: new Date('2026-12-12T21:50:00Z'),
        context: { matchId: 'match', tier: 'EXACT_SCORE', isDouble: false },
      },
    ]);
  });

  it('adds the Man of the Match part in the same category once it earned points', () => {
    const entries = listLedgerEntriesOfPredictions([scored({ motmPoints: 5 })]);
    expect(entries.map(({ sourceType, category, points }) => ({ sourceType, category, points }))).toEqual([
      { sourceType: 'PREDICTION_SCORE', category: 'PREDICTION', points: 10 },
      { sourceType: 'PREDICTION_MOTM', category: 'PREDICTION', points: 5 },
    ]);
  });

  it('writes nothing for parts worth 0 or not decided yet', () => {
    expect(listLedgerEntriesOfPredictions([scored({ scorePoints: 0, motmPoints: 0 })])).toEqual([]);
    expect(listLedgerEntriesOfPredictions([scored({ scorePoints: 0, motmPoints: null })])).toEqual([]);
  });
});
