import type { ContentFilter, ContentSelector } from '@modules/question-bank';

export interface PickedContent {
  contentIds: string[];
  /** How many of `contentIds` (at the end) the players had seen before: the bank was short. */
  repeatedCount: number;
}

/**
 * DEC-44: questions none of the players has seen, at random. When the bank cannot fill the battle, the
 * missing rounds are the seen questions they saw longest ago, played after the fresh ones. `pickedAlready`
 * (an earlier segment of the same battle, 08 §19.4) is never picked, not even as a repeat.
 */
export async function pickContentSkippingSeen(
  selector: Pick<ContentSelector, 'pickContentIds' | 'pickContentIdsInGivenOrder'>,
  filter: ContentFilter,
  seenContentIdsMostRecentFirst: readonly string[],
  pickedAlready: readonly string[] = [],
): Promise<PickedContent> {
  const fresh = await selector.pickContentIds({
    ...filter,
    excludeContentIds: [...pickedAlready, ...seenContentIdsMostRecentFirst],
  });
  const missing = filter.count - fresh.length;
  const repeatable = seenContentIdsMostRecentFirst.filter((contentId) => !pickedAlready.includes(contentId));
  if (missing === 0 || repeatable.length === 0) return { contentIds: fresh, repeatedCount: 0 };
  const repeated = await selector.pickContentIdsInGivenOrder({ ...filter, count: missing }, [...repeatable].reverse());
  return { contentIds: [...fresh, ...repeated], repeatedCount: repeated.length };
}
