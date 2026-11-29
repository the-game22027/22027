import { Command, CommandRunner, Option } from 'nest-commander';
import { ModuleRef } from '@nestjs/core';
import { AppConfig } from '@shared/infrastructure/config';
import { ShowcaseSeeder } from '../../application/showcase-seeder';

@Command({
  name: 'dev:seed-showcase',
  description:
    'Development only: create the showcase account with friends, requests, matches and predictions, so every screen has content',
})
export class SeedShowcaseCommand extends CommandRunner {
  constructor(
    private readonly config: AppConfig,
    private readonly modules: ModuleRef,
  ) {
    super();
  }

  @Option({ flags: '--password <password>', description: 'Password of the showcase account (used when it is created)' })
  parsePassword(value: string): string {
    return value;
  }

  async run(_params: string[], options: { password?: string }): Promise<void> {
    // Checked before anything else is built: in production the seeder is not even registered.
    if (this.config.isProduction) throw new Error('dev:seed-showcase is refused when NODE_ENV=production');
    if (!options.password) throw new Error('Pass --password <password> for the showcase account.');
    const seeder = this.modules.get(ShowcaseSeeder, { strict: false });
    const { lines } = await seeder.seed(options.password);
    process.stdout.write(`${lines.join('\n')}\n`);
  }
}
