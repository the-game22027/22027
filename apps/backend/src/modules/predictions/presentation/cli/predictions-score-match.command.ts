import { Command, CommandRunner } from 'nest-commander';
import { z } from 'zod';
import { ScoreMatchPredictions } from '../../application/score-match-predictions';

@Command({
  name: 'predictions:score-match',
  arguments: '<matchId>',
  description: 'Score every prediction of a finished match at its current state and record the points (03 §1.7)',
})
export class PredictionsScoreMatchCommand extends CommandRunner {
  constructor(private readonly scoreMatch: ScoreMatchPredictions) {
    super();
  }

  async run([matchId]: string[]): Promise<void> {
    const outcome = await this.scoreMatch.scoreMatchAtCurrentState(z.uuid().parse(matchId));
    process.stdout.write(`${JSON.stringify(outcome)}\n`);
  }
}
