# Respect a per-minute limit by spacing calls
> When a provider allows N calls a minute, make the client wait between calls instead of firing them and handling 429.

**Problem:** football-data.org's free plan allows 10 calls a minute. A sync that asks six competitions back to back is fine, but a second sync, or a bigger list, would hit HTTP 429 and lose data.

**How:**
- Keep the time of the last call in the client and `sleep` until `minInterval` has passed (`FOOTBALL_DATA_ORG_MIN_REQUEST_INTERVAL_MS`, 6.5 s ≈ 9 a minute).
- Inject the `fetch` and the `sleep` function, so a test runs six calls instantly and still checks that five waits happened.
- One call per competition for the whole date range, not one per day: fewer calls is the best rate limiting.
- A 401/403 is a `NonRetryableFootballProviderError`: stop the sync. One failing competition (5xx, network) is logged and skipped.

**In our code:** [football-data-org-http-client.ts](../../apps/backend/src/modules/football/infrastructure/football-data-org/football-data-org-http-client.ts), [football-data-org-provider.ts](../../apps/backend/src/modules/football/infrastructure/football-data-org/football-data-org-provider.ts), ADR-0036.

**Watch out:** a `Response` body can be read once; a test that returns the same `Response` object for every call gets an empty body from the second call.

**Check yourself:** Why space calls in the client and not lower the sync interval?
<details><summary>Answer</summary>The limit counts calls per minute inside one sync run; the hourly interval does not change that burst of six calls.</details>
