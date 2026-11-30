# Quota-aware external adapter behind a port
> Plug a rate-limited third-party API behind the same interface as your mock, and enforce its quota inside the adapter.

**Problem:** A sync loop written for an unlimited local mock (`pastDays=30`, `futureDays=60`, squads for every match) burns a 100-request/day free API quota on its very first run.

**How:**
- Keep the default provider local and free (`FOOTBALL_PROVIDER=mock`); opt into the real adapter via config (`FOOTBALL_PROVIDER=api-football` + `API_FOOTBALL_KEY`).
- Pick endpoints that match the provider's tier rules: `/fixtures?date=YYYY-MM-DD` fetches all leagues for one day in 1 call (and works on Free plans where per-season queries are blocked).
- Cap work inside the adapter: clamp days to the plan window (`API_FOOTBALL_ALLOWED_PAST_DAYS` / `_FUTURE_DAYS`, default 1/1) and `API_FOOTBALL_MAX_DAYS_PER_SYNC`, skip `/fixtures/lineups` on future `SCHEDULED` matches, and cap squad requests per run.
- Turn an `errors.plan` reply into a non-retryable error, so the job fails once instead of burning quota on retries.
- Use deterministic derived timestamps (`endedAt` from `kickoffAt`) when the API omits them, so repeated syncs stay `UNCHANGED` instead of emitting fake correction events.

**In our code:** [api-football-provider.ts](../../apps/backend/src/modules/football/infrastructure/api-football/api-football-provider.ts), [api-football-mapper.ts](../../apps/backend/src/modules/football/infrastructure/api-football/api-football-mapper.ts), [api-football-http-client.ts](../../apps/backend/src/modules/football/infrastructure/api-football/api-football-http-client.ts), [football-sync.processor.ts](../../apps/backend/src/modules/football/presentation/football-sync.processor.ts), [football-ingestion.module.ts](../../apps/backend/src/modules/football/football-ingestion.module.ts).

**Watch out:**
- API-Football returns HTTP `200` even for auth, quota, and plan errors—always inspect the JSON `errors` field.
- Never pass provider-specific country codes (`GB-ENG`) straight into `CHAR(2)` database columns without normalizing.

**Check yourself:** Why did we put the day cap and squad skip rules inside `ApiFootballProvider` instead of shrinking `FOOTBALL_SYNC_PAST_DAYS` globally?
<details><summary>Answer</summary>The cap is a quirk of API-Football's rate limit, not a domain rule. Keeping it in the adapter leaves the mock provider and future paid adapters untouched.</details>
