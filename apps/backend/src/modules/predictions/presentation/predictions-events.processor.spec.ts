import type { Job } from 'bullmq';
import type { OutboxEnvelope } from '@shared/infrastructure/outbox';
import type { ScoreMatchPredictions } from '../application/score-match-predictions';
import { PredictionsEventsProcessor } from './predictions-events.processor';

const MATCH_ID = '01939d6e-0000-7000-8000-000000000001';
const jobOf = (type: string, payload: unknown) => ({ data: { type, payload } }) as unknown as Job<OutboxEnvelope>;

describe('PredictionsEventsProcessor', () => {
  const scoreMatchAtCurrentState = jest.fn().mockResolvedValue({ kind: 'NOT_FINISHED' });
  const processor = new PredictionsEventsProcessor({ scoreMatchAtCurrentState } as unknown as ScoreMatchPredictions);

  beforeEach(() => scoreMatchAtCurrentState.mockClear());

  it.each(['MatchFinished', 'MatchResultCorrected', 'MatchFinalFactsStored'])(
    'scores the match of %s',
    async (type) => {
      await processor.process(jobOf(type, { matchId: MATCH_ID, score: { home: 1, away: 0 } }));
      expect(scoreMatchAtCurrentState).toHaveBeenCalledWith(MATCH_ID);
    },
  );

  it('refuses an event it does not handle', async () => {
    await expect(processor.process(jobOf('MatchStarted', { matchId: MATCH_ID }))).rejects.toThrow(/MatchStarted/);
    expect(scoreMatchAtCurrentState).not.toHaveBeenCalled();
  });
});
