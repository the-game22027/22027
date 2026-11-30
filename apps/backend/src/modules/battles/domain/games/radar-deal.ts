import type { RandomSource } from '../random-source';
import type { RadarProfile } from './radar-reading';

export interface RadarDealConfig {
  cardsPerDeal: number;
  /** Cuts of the pool, best known first, as shares: `[0.33, 0.66]` makes an easy, a medium and a hard third. */
  bands: readonly number[];
}

/**
 * One player's cards (08 §22.5): one random player from each band of the pool, easiest band first, so every deal
 * holds a well-known player and a hard one. `pool` is best known first; `excluded` holds players already dealt in
 * this battle or to the other player. A band with nobody left borrows from the whole pool, so a small topic pool
 * still deals; fewer players than cards deals what exists.
 */
export function dealRadarCards(
  pool: readonly RadarProfile[],
  excluded: ReadonlySet<string>,
  config: RadarDealConfig,
  random: RandomSource,
): RadarProfile[] {
  const available = pool.filter((player) => !excluded.has(player.entityId));
  const edges = [0, ...config.bands.map((share) => Math.floor(share * available.length)), available.length];
  const dealt: RadarProfile[] = [];
  const isFree = (player: RadarProfile) => !dealt.some((card) => card.entityId === player.entityId);
  for (let card = 0; card < config.cardsPerDeal; card += 1) {
    const band = card % (edges.length - 1);
    const inBand = available.slice(edges[band], edges[band + 1]).filter(isFree);
    const choices = inBand.length > 0 ? inBand : available.filter(isFree);
    const chosen = choices[Math.floor(random.next() * choices.length)];
    if (!chosen) break;
    dealt.push(chosen);
  }
  return dealt;
}
