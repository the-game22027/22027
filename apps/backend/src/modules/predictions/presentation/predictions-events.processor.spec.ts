import type { Job } from 'bullmq';
import type { OutboxEnvelope } from '@shared/infrastructure/outbox';
import type { ScoreMatchPredictions } from '../application/score-match-predictions';
import type { VoidMatchPredictions } from '../application/void-match-predictions';
import { PredictionsEventsProcessor, VOID_STALE_MATCHES_JOB } from './predictions-events.processor';

const MATCH_ID = '01939d6e-0000-7000-8000-000000000001';
const jobOf = (type: string, payload: unknown) =>
  ({ name: type, data: { type, payload } }) as unknown as Job<OutboxEnvelope>;

describe('PredictionsEventsProcessor', () => {
  const scoreMatchAtCurrentState = jest.fn().mockResolvedValue({ kind: 'NOT_FINISHED' });
  const voidPredictionsOfMatch = jest.fn().mockResolvedValue({ predictions: 0, ledgerEntriesSuperseded: 0 });
  const voidStaleMatches = jest.fn().mockResolvedValue({ matches: 0, predictions: 0 });
  const processor = new PredictionsEventsProcessor(
    { scoreMatchAtCurrentState } as unknown as ScoreMatchPredictions,
    { voidPredictionsOfMatch, voidStaleMatches } as unknown as VoidMatchPredictions,
  );

  beforeEach(() => {
    scoreMatchAtCurrentState.mockClear();
    voidPredictionsOfMatch.mockClear();
    voidStaleMatches.mockClear();
  });

  it.each(['MatchFinished', 'MatchResultCorrected', 'MatchFinalFactsStored'])(
    'scores the match of %s',
    async (type) => {
      await processor.process(jobOf(type, { matchId: MATCH_ID, score: { home: 1, away: 0 } }));
      expect(scoreMatchAtCurrentState).toHaveBeenCalledWith(MATCH_ID);
      expect(voidPredictionsOfMatch).not.toHaveBeenCalled();
    },
  );

  it('voids the match of MatchCancelled', async () => {
    await processor.process(jobOf('MatchCancelled', { matchId: MATCH_ID, reason: null }));
    expect(voidPredictionsOfMatch).toHaveBeenCalledWith(MATCH_ID);
    expect(scoreMatchAtCurrentState).not.toHaveBeenCalled();
  });

  it('voids stale matches from the hourly job', async () => {
    await processor.process({ name: VOID_STALE_MATCHES_JOB } as Job<OutboxEnvelope>);
    expect(voidStaleMatches).toHaveBeenCalled();
    expect(scoreMatchAtCurrentState).not.toHaveBeenCalled();
  });

  it('refuses an event it does not handle', async () => {
    await expect(processor.process(jobOf('MatchStarted', { matchId: MATCH_ID }))).rejects.toThrow(/MatchStarted/);
    expect(scoreMatchAtCurrentState).not.toHaveBeenCalled();
    expect(voidPredictionsOfMatch).not.toHaveBeenCalled();
  });
});
