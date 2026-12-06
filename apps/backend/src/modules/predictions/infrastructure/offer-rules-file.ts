import { readFileSync } from 'node:fs';
import { z } from 'zod';
import type { OfferRules } from '../application/ports/offered-match-repository';

const rulesFile = z
  .strictObject({
    competitions: z.array(
      z.strictObject({
        code: z.string().min(1),
        offers: z.enum(['KNOCKOUT_OR_BIG_TEAMS', 'BIG_TEAMS']),
        topOfTable: z.number().int().min(1).optional(),
      }),
    ),
    bigTeams: z.array(
      z.strictObject({
        name: z.string().min(1),
        country: z.string().length(2),
        refs: z.record(z.string().min(1), z.string().min(1)),
      }),
    ),
  })
  .refine(({ competitions }) => new Set(competitions.map((entry) => entry.code)).size === competitions.length, {
    message: 'competition codes must be unique',
    path: ['competitions'],
  });

/** Reads which matches are offered for prediction (03 §1.6). Fails the boot on a bad file. */
export function loadOfferRulesFile(path: string): OfferRules {
  const result = rulesFile.safeParse(JSON.parse(readFileSync(path, 'utf8')));
  if (!result.success) throw new Error(`Invalid offer rules ${path}:\n${z.prettifyError(result.error)}`);
  return result.data;
}
