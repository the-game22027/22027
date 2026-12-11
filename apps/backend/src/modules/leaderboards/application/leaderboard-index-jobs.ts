/** Queue for rebuilds and the hourly drift check. Separate from the projection queue so a rebuild does not block scoring. */
export const LEADERBOARD_INDEX_QUEUE = 'leaderboards-index';

export const REBUILD_INDEX_JOB = 'rebuild-index';

/** Name from 03 §5.8. */
export const VERIFY_INDEX_JOB = 'leaderboards:verify-index';
