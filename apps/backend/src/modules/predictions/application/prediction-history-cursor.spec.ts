import { encodeCursor, InvalidCursorError } from '@shared/kernel';
import { positionOfPredictionHistory } from './prediction-history-cursor';

const PREDICTION_ID = '01939d6e-0000-7000-8000-000000000001';

describe('positionOfPredictionHistory', () => {
  it('reads the kickoff and the prediction id', () => {
    const position = positionOfPredictionHistory(encodeCursor({ k: '2026-12-01T18:00:00.000Z', i: PREDICTION_ID }));
    expect(position).toEqual({ kickoffAt: new Date('2026-12-01T18:00:00.000Z'), predictionId: PREDICTION_ID });
  });

  it.each([
    ['not base64 json', 'not-a-cursor'],
    ['a kickoff that is not a date', encodeCursor({ k: 'tuesday', i: PREDICTION_ID })],
    ['a prediction id that is not a uuid', encodeCursor({ k: '2026-12-01T18:00:00.000Z', i: 'x' })],
    ['a missing prediction id', encodeCursor({ k: '2026-12-01T18:00:00.000Z' })],
  ])('rejects %s', (_name, cursor) => {
    expect(() => positionOfPredictionHistory(cursor)).toThrow(InvalidCursorError);
  });
});
