import { Command, CommandRunner } from 'nest-commander';
import { z } from 'zod';
import { RebuildLeaderboardIndex } from '../../application/rebuild-leaderboard-index';

@Command({
  name: 'leaderboards:rebuild-index',
  arguments: '[periodId]',
  description: 'Rebuild a Redis rank index from Postgres. Omit the period to rebuild every one (03 §5.8)',
})
export class LeaderboardsRebuildIndexCommand extends CommandRunner {
  constructor(private readonly rebuild: RebuildLeaderboardIndex) {
    super();
  }

  async run(inputs: string[]): Promise<void> {
    const periodId = inputs[0];
    if (!periodId) {
      const rebuilt = await this.rebuild.rebuildEveryPeriodFromPostgres();
      process.stdout.write(`rebuilt ${rebuilt} periods\n`);
      return;
    }
    const outcome = await this.rebuild.rebuildPeriodFromPostgres(z.uuid().parse(periodId));
    if (outcome === 'missing') throw new Error(`No leaderboard period ${periodId}`);
    process.stdout.write(`${outcome} ${periodId}\n`);
  }
}
