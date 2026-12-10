import { readFile } from 'node:fs/promises';
import { Command, CommandRunner } from 'nest-commander';
import { z } from 'zod';
import { AppConfig } from '@shared/infrastructure/config';
import { ActivatePredictionRuleSet } from '../../application/prediction-rule-set';

const ruleSetFile = z.strictObject({ devOnly: z.boolean(), name: z.string().min(1), config: z.unknown() });

@Command({
  name: 'predictions:activate-rule-set',
  arguments: '<file>',
  description:
    'Activate a PREDICTION scoring rule set: the points of every match scored for the first time after it (03 §1.7)',
})
export class PredictionsActivateRuleSetCommand extends CommandRunner {
  constructor(
    private readonly activation: ActivatePredictionRuleSet,
    private readonly config: AppConfig,
  ) {
    super();
  }

  async run([file]: string[]): Promise<void> {
    const { devOnly, name, config } = ruleSetFile.parse(JSON.parse(await readFile(file, 'utf8')));
    if (devOnly && this.config.isProduction) {
      throw new Error(`${file} holds placeholder values ("devOnly": true); production needs reviewed values (DEC-01)`);
    }
    const { version, activated } = await this.activation.activatePredictionRuleSet(name, config, 'cli');
    process.stdout.write(
      activated
        ? `PREDICTION rule set version ${String(version)} is now active\n`
        : `PREDICTION rule set version ${String(version)} already has this config, nothing changed\n`,
    );
  }
}
