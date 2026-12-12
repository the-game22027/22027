# learn/

Short concept cards, one concept per file, grouped by track, written while we build. Read a card in about 2 minutes.

**Start here:** [WHAT-WE-BUILT.md](WHAT-WE-BUILT.md), the whole project so far, in Egyptian Arabic.

## Card format (keep it this short)

```
# Concept
> One-line definition.

**Problem:** what breaks without it.
**How:** 2-4 bullets.
**In our code:** links.
**Watch out:** 1-2 traps.
**Check yourself:** one interview-style question, answer folded below.
```

Rules: no history lessons, no filler, max ~30 lines. If it needs more, it is two concepts.

## Tracks

| Folder | What goes in it |
|---|---|
| [architecture/](architecture/) | How the code is split and wired: modules, layers, DI, patterns |
| [backend/](backend/) | Server-side building blocks: APIs, errors, events, config, auth |
| [database/](database/) | Schema design, migrations, transactions, indexes, locking |
| [testing/](testing/) | Test levels, test design, test tooling |
| [security/](security/) | Auth, tokens, keys, secrets, common attacks |
| [devops/](devops/) | CI/CD, Docker, health checks, monitoring, deployment |
| [mobile/](mobile/) | Flutter side: API client, state, real-time, store release |
| [redis/](redis/) | Redis and in-memory tools: data types, atomicity, TTLs, queues, persistence, production |
| [data/](data/) | The Python pipeline: turning football facts into questions |

New tracks are added when the first card needs one.

### Redis track: reading order

About 35 minutes in total. Cards marked *later* explain tools we have not needed yet, and when we will.

1. [what-redis-is](redis/what-redis-is.md): in memory, one command at a time, Postgres stays the truth
2. [data-types](redis/data-types.md): strings, hashes, lists, sets, sorted sets, streams
3. [keys-naming-and-scan](redis/keys-naming-and-scan.md): `area:kind:id`, and `SCAN` instead of `KEYS`
4. [ttl-and-expiry](redis/ttl-and-expiry.md): keys that clean themselves up after a crash
5. [set-nx-claims-and-locks](redis/set-nx-claims-and-locks.md): one winner, release only what you own
6. [multi-exec-pipelines-and-scripts](redis/multi-exec-pipelines-and-scripts.md): batch, transaction or script
7. [atomic-redis-scripts](database/atomic-redis-scripts.md): read, decide and change in one Lua script
8. [sorted-sets-for-queues-and-rankings](redis/sorted-sets-for-queues-and-rankings.md): matchmaking queue, and board ranks from a sorted set rebuilt from Postgres (ADR-0043)
9. [client-connections-and-outages](redis/client-connections-and-outages.md): fail fast, fail open or pause, per feature
10. [bullmq-on-redis](redis/bullmq-on-redis.md): queues, jobs, workers, retries, schedulers
11. [persistence-rdb-and-aof](redis/persistence-rdb-and-aof.md): surviving a restart; persistence is not a backup
12. [memory-and-eviction](redis/memory-and-eviction.md): `noeviction` for queues, LRU for caches
13. [rate-limit-algorithms](redis/rate-limit-algorithms.md): fixed window (ours) vs sliding vs token bucket
14. [inspecting-redis](redis/inspecting-redis.md): `redis-cli` commands for our keys
15. [caching-patterns](redis/caching-patterns.md) *later*: cache-aside, invalidation, stampedes
16. [pub-sub-and-streams](redis/pub-sub-and-streams.md) *later*: several API instances, Socket.IO adapter
17. [redis-in-production](redis/redis-in-production.md) *later*: replicas, Sentinel, Cluster, security, licence
18. [peek-then-take](redis/peek-then-take.md): decide with data Redis lacks, then take only if nothing changed
19. [alternatives-and-similar-tools](redis/alternatives-and-similar-tools.md): Valkey, Memcached, RabbitMQ, Kafka, Postgres queues

## Index

| Card | Phase | One line |
|---|---|---|
| [architecture/modular-monolith](architecture/modular-monolith.md) | P0 | One deployable, strict module walls inside |
| [architecture/layers-and-ports](architecture/layers-and-ports.md) | P0 | Business rules don't know about frameworks |
| [architecture/dependency-injection](architecture/dependency-injection.md) | P0 | Classes ask for what they need; the container builds them |
| [backend/transactional-outbox](backend/transactional-outbox.md) | P0 | Save the event in the same transaction as the change |
| [backend/idempotency](backend/idempotency.md) | P0 | Doing it twice has the same effect as once |
| [backend/leases](backend/leases.md) | P0 | Claim work for a limited time; a crash cleans itself up |
| [backend/retries-and-dead-letters](backend/retries-and-dead-letters.md) | P0 | Growing gaps with jitter, then set it aside for a person |
| [backend/errors-problem-details](backend/errors-problem-details.md) | P0 | Domain errors have a kind; one filter maps kind → HTTP |
| [backend/request-id-and-logs](backend/request-id-and-logs.md) | P0 | One id follows a request through every log line |
| [backend/fail-fast-config](backend/fail-fast-config.md) | P0 | Bad config crashes at boot, not at 3am |
| [database/migrations](database/migrations.md) | P0 | Schema changes are versioned code |
| [testing/testing-levels](testing/testing-levels.md) | P0 | Unit for rules, integration for the DB, e2e for flows |
| [devops/ci](devops/ci.md) | P0 | Every PR proves the code still works |
| [devops/health-checks](devops/health-checks.md) | P0 | Live = process is up; ready = it can serve traffic |
| [devops/git-worktrees](devops/git-worktrees.md) | M0 | One repo, several folders, one branch each: parallel sessions |
| [security/jwt](security/jwt.md) | P1 | Signed, readable, short-lived; verify alg, iss, aud, exp |
| [security/hashing-tokens-at-rest](security/hashing-tokens-at-rest.md) | P1 | Store SHA-256 of the token, never the token |
| [security/oidc-id-token-verification](security/oidc-id-token-verification.md) | P1 | Check Google's signature, issuer, our audience, expiry; the user is `sub` |
| [security/refresh-token-rotation](security/refresh-token-rotation.md) | P1 | New token on every refresh; an old one coming back revokes the family |
| [database/row-locking-and-races](database/row-locking-and-races.md) | P1 | `FOR UPDATE` and `UNIQUE` + `ON CONFLICT` beat read-check-write |
| [security/authn-vs-authz](security/authn-vs-authz.md) | P1 | 401: who are you. 403/404: may you do this |
| [backend/rate-limiting](backend/rate-limiting.md) | P1 | Redis counter per client and window; 429 with `Retry-After` |
| [database/soft-delete](database/soft-delete.md) | P1 | Mark as deleted, keep the row, allow undo |
| [database/read-committed](database/read-committed.md) | P1 | Each statement has its own snapshot; lock first, then update |
| [backend/websocket-handshake-auth](backend/websocket-handshake-auth.md) | P1 | Refuse the socket at the handshake |
| [database/transactions-acid](database/transactions-acid.md) | P1 | All or nothing; no network calls inside |
| [backend/http-status-codes](backend/http-status-codes.md) | P1 | The status tells the client what to do next |
| [security/public-private-keys](security/public-private-keys.md) | P1 | Private signs, public verifies; `kid` enables rotation |
| [backend/validation-at-the-edge](backend/validation-at-the-edge.md) | P1 | Shape in the DTO, rules in the domain, uniqueness in the database |
| [database/keyset-pagination](database/keyset-pagination.md) | P2 | "Rows after this one", not "skip N" |
| [database/composite-indexes](database/composite-indexes.md) | P2 | Equality columns first, then the sort column |
| [backend/translated-names](backend/translated-names.md) | P2 | `names` JSONB; pick the language at the edge |
| [backend/request-pipeline](backend/request-pipeline.md) | P2 | Middleware → guard → interceptor → pipe → handler → filter |
| [backend/state-machines](backend/state-machines.md) | P2 | Allowed states, allowed moves, events from transitions |
| [backend/out-of-order-updates](backend/out-of-order-updates.md) | P2 | Ignore anything not newer than what you stored |
| [database/optimistic-vs-pessimistic-locking](database/optimistic-vs-pessimistic-locking.md) | P2 | Lock and wait, or detect the conflict when writing |
| [backend/scheduled-jobs](backend/scheduled-jobs.md) | P2 | Timers in a worker; idempotent, retried, recorded |
| [backend/cli-entry-points](backend/cli-entry-points.md) | P2 | Same app, started by a command; commands are thin like controllers |
| [backend/simulating-time](backend/simulating-time.md) | P2 | Plan the steps as pure data; speed only divides the waits |
| [database/database-clock-deadlines](database/database-clock-deadlines.md) | P3 | One clock judges the deadline: `now()` in SQL |
| [database/shared-vs-exclusive-locks](database/shared-vs-exclusive-locks.md) | P3 | `FOR SHARE` for many readers, `FOR UPDATE` for one writer |
| [backend/content-hash](backend/content-hash.md) | P5 | Fingerprint what matters; one string tells same from changed |
| [backend/immutable-served-content](backend/immutable-served-content.md) | P5 | Once players may have seen it, add a version instead of editing |
| [database/partial-unique-index](database/partial-unique-index.md) | P5 | Unique only among rows matching a `WHERE`: one correct option |
| [database/advisory-locks](database/advisory-locks.md) | P5 | Lock a name, not a row, when there is no row to lock yet |
| [architecture/functional-core-imperative-shell](architecture/functional-core-imperative-shell.md) | G0 | Pure rules return effects; the engine does the I/O |
| [backend/one-at-a-time-per-game](backend/one-at-a-time-per-game.md) | G0 | One input queue per battle makes "first buzz" exact |
| [backend/secret-simultaneous-moves](backend/secret-simultaneous-moves.md) | N0 | Hold both picks on the server, reveal them together, auto-pick at the deadline |
| [backend/private-results-in-acks](backend/private-results-in-acks.md) | N1 | One player's private result goes in their ack or their copy of a shared event, never in a lone event that leaves a `seq` gap |
| [backend/one-timer-per-phase](backend/one-timer-per-phase.md) | N2 | One deadline timer replaced on each phase change; the handler acts on the phase at firing time |
| [backend/lockout-instead-of-a-timer](backend/lockout-instead-of-a-timer.md) | N3 | A lockout is a `lockedUntil` timestamp checked on the next command; only things that must happen on their own get a timer |
| [backend/zero-one-breadth-first-search](backend/zero-one-breadth-first-search.md) | N4 | Cheapest path when steps cost 0 or 1: free steps to the front of the queue; HEX connection and the bot's aim |
| [database/wikidata-truthy-vs-full-statements](database/wikidata-truthy-vs-full-statements.md) | G0 | `wdt:` hides former clubs; read `p:/ps:/pq:` |
| [database/cache-external-responses](database/cache-external-responses.md) | D.1 | Keep raw answers keyed by the request; re-runs are offline |
| [database/bulk-upsert-with-unnest](database/bulk-upsert-with-unnest.md) | P5.2 | Columns as arrays, one statement for thousands of rows |
| [backend/discriminated-unions](backend/discriminated-unions.md) | P5.2 | One shape per kind; the tag narrows the type |
| [backend/http-caching-etag](backend/http-caching-etag.md) | P5.2 | Tag the version; `304` when the client already has it |
| [database/random-rows-in-sql](database/random-rows-in-sql.md) | P5.2 | Filter in `WHERE`, then `ORDER BY random() LIMIT n` |
| [database/keep-array-order-with-ordinality](database/keep-array-order-with-ordinality.md) | DEC-44 | `unnest ... WITH ORDINALITY` keeps a list's order; refill with what was seen longest ago |
| [database/one-record-from-several-sources](database/one-record-from-several-sources.md) | N5 | Source priority plus a disagreement gate: one lineup per match and team |
| [database/graph-in-a-table](database/graph-in-a-table.md) | N8 | Edges as rows keyed `(from, type, to)`: a one-hop lookup is one index range; counts kept at import |
| [data/backtracking-search](data/backtracking-search.md) | N7 | Walk a path step by step, prune early, undo with `pop()`: every five-room thread from a final |
| [database/self-join-intersection](database/self-join-intersection.md) | N9 | Join a table to itself on the neighbour: "in both lists" is one query on two index ranges |
| [mobile/generated-rest-client](mobile/generated-rest-client.md) | M0 | The contract generates the client; regenerate, never hand-edit |
| [mobile/build-runner-part-files](mobile/build-runner-part-files.md) | M1.5 | What `.g.dart` files are: JSON and `copyWith` code written by `build_runner` |
| [mobile/secure-token-storage](mobile/secure-token-storage.md) | M0 | Tokens in the OS keystore; the server's 401 decides expiry |
| [mobile/riverpod-providers-as-di](mobile/riverpod-providers-as-di.md) | M0 | Providers build dependencies; tests swap them with overrides |
| [mobile/go-router-redirect-guard](mobile/go-router-redirect-guard.md) | M0 | One pure function decides where each player may go |
| [mobile/app-links](mobile/app-links.md) | P8e | An `https` room link opens the app when the host's `assetlinks.json` lists our app id and signing key; otherwise the fallback page |
| [mobile/design-tokens](mobile/design-tokens.md) | M2 phase 0 | Name colours, spacing and type once; screens use names; a test refuses raw values |
| [mobile/stateful-shell-route](mobile/stateful-shell-route.md) | M2 phase 0 | One navigation stack per tab under a shared bottom bar; the arena pushed over it |
| [mobile/rtl-and-localization](mobile/rtl-and-localization.md) | M0 | ARB strings and directional layouts; Arabic flips to RTL |
| [mobile/refresh-token-rotation-on-the-client](mobile/refresh-token-rotation-on-the-client.md) | M1 | One refresh for parallel 401s; only a refused refresh signs out |
| [mobile/google-id-token-sign-in](mobile/google-id-token-sign-in.md) | M1 | Google signs a token for our client id; the backend checks it |
| [mobile/reauthentication-before-sensitive-actions](mobile/reauthentication-before-sensitive-actions.md) | M1 | Sign in again, check it is the same player, then delete |
| [mobile/dispose-controllers-with-their-widget](mobile/dispose-controllers-with-their-widget.md) | M1 | Controllers live and die with their widget's `State` |
| [mobile/etag-conditional-download](mobile/etag-conditional-download.md) | M1.5 | Download a big file only when its version changed (used for the answer catalog until ADR-0021) |
| [mobile/riverpod-paused-providers](mobile/riverpod-paused-providers.md) | M1.5 | A provider without a listener does not retry |
| [mobile/server-clock-offset](mobile/server-clock-offset.md) | M1.5 | Countdowns use the server clock, estimated from the fastest `time:sync` |
| [mobile/sequenced-events-and-resync](mobile/sequenced-events-and-resync.md) | M1.5 | Apply battle events strictly by `seq`; a gap means resync |
| [mobile/server-sent-action-flags](mobile/server-sent-action-flags.md) | N10 | The server says what you may do and what only you may see; the app never works it out |
| [mobile/server-sent-totals](mobile/server-sent-totals.md) | M2 | The server sends round totals and point values; the app never adds points up or copies the rules |
| [mobile/game-modules-and-a-registry](mobile/game-modules-and-a-registry.md) | M1.6 | Each game plugs into the engine through one contract; only the registry knows every game |
| [mobile/custom-painter-worlds](mobile/custom-painter-worlds.md) | M2 | Backgrounds drawn in code: a look per state, blended by one engine, still in between |
| [mobile/looping-worlds-and-reduced-motion](mobile/looping-worlds-and-reduced-motion.md) | M2 | A moving background as a looping 0..1 value, and standing still when motion is off |
| [testing/real-data-smoke-run](testing/real-data-smoke-run.md) | D.2 | Run the real pipeline once; the strict importer finds what fixtures miss |
| [devops/deterministic-output](devops/deterministic-output.md) | D.2 | Same input, same bytes: sort everything, no randomness, no timestamps |
| [devops/ci-job-timeouts](devops/ci-job-timeouts.md) | CI | A time limit per job: a stuck runner fails in minutes, not after 6 hours |
| [backend/never-block-boot-on-a-dependency](backend/never-block-boot-on-a-dependency.md) | P6.1 | Start even when Redis or Postgres is down; clean up in the background |
| [testing/seeded-randomness](testing/seeded-randomness.md) | P6.1 | A stored seed makes bot decisions replayable and testable |
| [backend/localize-per-viewer](backend/localize-per-viewer.md) | P6.2 | Store facts; render each player's text in their language at send time |
| [database/atomic-redis-scripts](database/atomic-redis-scripts.md) | P6.3 | Read, decide and change inside one Lua script: no race between matcher and leave |
| [redis/what-redis-is](redis/what-redis-is.md) | Redis | In-memory key-value server; Postgres stays the source of truth |
| [redis/data-types](redis/data-types.md) | Redis | Pick the type by the question you need answered in one command |
| [redis/keys-naming-and-scan](redis/keys-naming-and-scan.md) | Redis | `area:kind:id` names; walk keys with `SCAN`, never `KEYS` |
| [redis/ttl-and-expiry](redis/ttl-and-expiry.md) | Redis | Set value and expiry in one command; a TTL is a crash backstop |
| [redis/set-nx-claims-and-locks](redis/set-nx-claims-and-locks.md) | Redis | `SET NX EX` picks one winner; compare before release |
| [redis/multi-exec-pipelines-and-scripts](redis/multi-exec-pipelines-and-scripts.md) | Redis | Pipeline saves trips, `MULTI` groups writes, Lua can decide |
| [redis/sorted-sets-for-queues-and-rankings](redis/sorted-sets-for-queues-and-rankings.md) | Redis | Score by time for queues, by points for rankings |
| [redis/client-connections-and-outages](redis/client-connections-and-outages.md) | Redis | Fail fast in the client; choose fail open or closed per feature |
| [redis/bullmq-on-redis](redis/bullmq-on-redis.md) | Redis | Jobs in Redis: queues, workers, retries, schedulers, Bull Board |
| [redis/persistence-rdb-and-aof](redis/persistence-rdb-and-aof.md) | Redis | Snapshots or a write log to survive restarts; not a backup |
| [redis/memory-and-eviction](redis/memory-and-eviction.md) | Redis | `noeviction` for queues and state, LRU only for caches |
| [redis/rate-limit-algorithms](redis/rate-limit-algorithms.md) | Redis | Fixed window, sliding log/counter, token bucket |
| [redis/inspecting-redis](redis/inspecting-redis.md) | Redis | `redis-cli` commands to see our real keys |
| [redis/caching-patterns](redis/caching-patterns.md) | later | Cache-aside, invalidation, stampedes; display data only |
| [redis/pub-sub-and-streams](redis/pub-sub-and-streams.md) | later | Fire-and-forget broadcast vs a stored, acknowledged log |
| [redis/redis-in-production](redis/redis-in-production.md) | later | Replicas, Sentinel, Cluster hash slots, security, licence |
| [redis/alternatives-and-similar-tools](redis/alternatives-and-similar-tools.md) | Redis | Valkey, Dragonfly, Memcached, RabbitMQ, Kafka, Postgres queues |
| [architecture/one-runner-per-mechanic](architecture/one-runner-per-mechanic.md) | P6.4 | The engine keeps what games share; one runner per mechanic owns a round |
| [testing/test-what-the-build-ships](testing/test-what-the-build-ships.md) | fix | Tests must compile like the build: Swagger plugin metadata in e2e |
| [backend/edit-distance-typo-tolerance](backend/edit-distance-typo-tolerance.md) | P6.6 | Few enough one-letter edits for the name's length: a typo, not a wrong answer |
| [database/gin-array-overlap](database/gin-array-overlap.md) | P8b | One query for many candidates: `search_forms && ARRAY[...]` uses the GIN index once for the whole list |
| [database/gin-index-array-contains](database/gin-index-array-contains.md) | P6.6 | Element → rows; `arr @> ARRAY[x]` uses it, `x = ANY(arr)` does not |
| [testing/shared-test-vectors](testing/shared-test-vectors.md) | P6.6 | Two implementations, one table of inputs and outputs, run in both |
| [architecture/append-only-ledger](architecture/append-only-ledger.md) | P6.5 | Add a row per award; totals and leaderboards are rebuildable sums |
| [backend/snapshot-rules-at-start](backend/snapshot-rules-at-start.md) | P6.5 | A battle keeps the rule set it started with; new rules apply from the next one |
| [backend/time-zone-period-boundaries](backend/time-zone-period-boundaries.md) | P6.5b | Store UTC; cut weeks and months at local midnight, across daylight saving |
| [database/recompute-instead-of-increment](database/recompute-instead-of-increment.md) | P6.5b | Write the sum from the source rows under a lock, never `+=` |
| [testing/library-state-shared-across-apps](testing/library-state-shared-across-apps.md) | P6.5b | Two Nest apps in one test process share static library state |
| [database/dedup-table-for-increments](database/dedup-table-for-increments.md) | P6.5c | Mark the event applied in the same transaction as the `+=` |
| [security/hide-existence-with-404](security/hide-existence-with-404.md) | P7 | A block answers like an unknown player, in both directions |
| [database/unordered-pair-rows](database/unordered-pair-rows.md) | P7 | Store A–B once, low id first; unique per pair with LEAST/GREATEST |
| [database/conflicts-inside-transactions](database/conflicts-inside-transactions.md) | P7 | An error aborts the transaction: use `ON CONFLICT DO NOTHING` and count rows |
| [database/trigram-search](database/trigram-search.md) | P7 | `pg_trgm` makes `ILIKE '%text%'` indexable; escape `%` and `_` |
| [redis/peek-then-take](redis/peek-then-take.md) | P7 | Read, decide with outside data, then take atomically only if unchanged |
| [backend/graceful-shutdown](backend/graceful-shutdown.md) | P7 | Refuse new work, finish queued work, then close the database |
| [backend/undo-a-step-that-already-happened](backend/undo-a-step-that-already-happened.md) | P8a | Claim the Redis guard first, release it if the locked transaction refuses: one action over two systems |
| [backend/rank-points-across-games](backend/rank-points-across-games.md) | P8d | Rank each game's raw score into a place, then add places, never raw scores of different games |
| [mobile/api-error-codes-as-typed-failures](mobile/api-error-codes-as-typed-failures.md) | M1.5 | Map problem+json codes to a feature enum so screens switch on typed reasons |
| [mobile/live-check-against-real-server](mobile/live-check-against-real-server.md) | M1.5 | Run the data layer against the real backend to test what the fakes assume |
| [mobile/widget-tests-run-frames-only-when-you-pump](mobile/widget-tests-run-frames-only-when-you-pump.md) | ADR-0031 | `setState` only schedules a rebuild; `pump` before tapping a button that just turned on |
| [mobile/tight-constraints-and-stack-fit](mobile/tight-constraints-and-stack-fit.md) | M2 | A tight parent ignores its child's size: `Center` loosens it, `StackFit.passthrough` stretches a stack's fill |
| [mobile/socket-open-while-signed-in](mobile/socket-open-while-signed-in.md) | P8e | Open the battle socket from the session, not from one screen; resync what was missed on every connect |
| [mobile/goldens-wait-for-implicit-animations](mobile/goldens-wait-for-implicit-animations.md) | M2 | Pump the time a tap's animations need before a golden; never `pumpAndSettle` with a ticking clock |
| [mobile/follow-scroll-direction-in-one-place](mobile/follow-scroll-direction-in-one-place.md) | M2 | One `NotificationListener` in the shell hears every tab's scroll; a plain-Dart tracker decides when the nav bar shrinks |
| [database/raw-landing-zone](database/raw-landing-zone.md) | D.3a | Keep outside files exactly as they arrived, with a checksum; clean in a later step |
| [database/copy-for-bulk-loads](database/copy-for-bulk-loads.md) | D.3a | `COPY … FROM STDIN` streams millions of rows; build names with `sql.Identifier` |
| [database/id-crosswalk](database/id-crosswalk.md) | D.3b | Map every outside id to our one id; exact ids first, names only with review |
| [database/wikidata-mul-labels](database/wikidata-mul-labels.md) | D.1 fix | `mul` = one name for all languages; use it as English only when `en` is missing |
| [database/youth-years-in-wikidata-careers](database/youth-years-in-wikidata-careers.md) | N1 | Wikidata mixes academy years into senior spells; clip careers to age 17 before building questions |
| [database/facet-counts-with-unnest](database/facet-counts-with-unnest.md) | P8c | Counts per tag in one query: `unnest(topics)` then `GROUP BY` tag and difficulty |
| [backend/bots-only-see-what-players-see](backend/bots-only-see-what-players-see.md) | N3 fix | A bot's guesses come from public information only; a signature without the answer makes peeking impossible |
| [backend/structured-arrays-over-flat-strings](backend/structured-arrays-over-flat-strings.md) | N3 | Send variable-width slots as `number[]`, never a joined string, to avoid ambiguity and length leaks |
| [data/bitset-intersection-for-constraints](data/bitset-intersection-for-constraints.md) | N10 | One bitmask per constraint card turns multi-card provability checks and tier dealing into bitwise AND + popcount |
| [data/facts-have-a-time](data/facts-have-a-time.md) | N10 | A club's league is true for some seasons only: join spells and league seasons on the years they share |
| [backend/rebuild-a-cache-when-the-data-changes](backend/rebuild-a-cache-when-the-data-changes.md) | N10 | Keep the facts index in memory, check the latest import id before each round, rebuild only when it changed |
| [backend/password-hashing-and-lockout](backend/password-hashing-and-lockout.md) | ADR-0031 | argon2id behind a limiter, one error for every failure, known devices so strangers cannot lock the owner out |
| [backend/expire-on-read](backend/expire-on-read.md) | P8e | Save `expires_at` and filter on every read instead of a timer per row; tidy the status when the row is touched anyway |
| [backend/optional-external-adapter-quota-guard](backend/optional-external-adapter-quota-guard.md) | P2+ | Plug a rate-limited API behind the provider port and cap days/lineups inside the adapter |
| [backend/rate-limit-by-spacing-calls](backend/rate-limit-by-spacing-calls.md) | P2+ | Respect a provider's calls-per-minute limit by spacing calls in the client |
| [backend/replace-the-set-on-every-sync](backend/replace-the-set-on-every-sync.md) | D.4 | Store the provider's current list exactly: delete and insert in one transaction |
| [mobile/keep-private-data-private-until-the-reveal](mobile/keep-private-data-private-until-the-reveal.md) | N13 | In a hidden-information game the app keeps your own entries and the others' counts, never their text |
| [backend/one-event-one-copy-per-viewer](backend/one-event-one-copy-per-viewer.md) | N12 | Build each viewer's copy of an event on the server; never send the full one and hide parts in the app |
| [backend/idempotency-key-per-command](backend/idempotency-key-per-command.md) | N13 | One clientMsgId covers one command: rows that belong to no command are saved with a null id |
| [mobile/play-a-server-sent-reveal-row-by-row](mobile/play-a-server-sent-reveal-row-by-row.md) | N13 | The server sends the whole reveal; the app only paces it |
| [mobile/remember-what-the-server-sends-once](mobile/remember-what-the-server-sends-once.md) | N7 | A fact that comes only in an ack is kept by the screen, with an honest fallback after a reconnect |
| [mobile/read-a-fact-from-the-protocol](mobile/read-a-fact-from-the-protocol.md) | N8 | A field the server does not send can be read from the protocol's rules (the ball's kind), never decided |
| [mobile/keep-what-the-next-event-clears](mobile/keep-what-the-next-event-clears.md) | N4 | Two events in one frame: read the first from the stream when the second clears the state |
| [mobile/clamp-for-display-never-for-rules](mobile/clamp-for-display-never-for-rules.md) | N2 | A control may keep a number sensible to show; the server still judges it |
| [mobile/show-each-player-their-own-truth](mobile/show-each-player-their-own-truth.md) | P8b | Hidden roles: show what this player was sent, never fill the gap |
| [mobile/show-server-utc-in-local-time](mobile/show-server-utc-in-local-time.md) | M2 | UTC in models and comparisons, local time only in text; pin goldens to local times |
| [mobile/subset-display-fonts](mobile/subset-display-fonts.md) | M2 | Ship only the letters a logo font will ever draw |
| [mobile/animated-scene-painter](mobile/animated-scene-painter.md) | Rebrand | One loop value 0 → 1 drives a whole animated scene; draw on a fixed stage and scale it like SVG `slice` |
| [mobile/lazy-slivers-stop-tickers](mobile/lazy-slivers-stop-tickers.md) | Rebrand | `CustomScrollView` + `SliverList.builder` build only rows near the screen, so off-screen animations stop |
| [mobile/shared-widget-moves-to-core](mobile/shared-widget-moves-to-core.md) | Rebrand | A widget a second feature needs moves to `core/` and takes plain values, never imports across features |
| [mobile/retheme-with-one-mapping](mobile/retheme-with-one-mapping.md) | M2 | Change a whole palette: tokens by job, one old→new mapping for every generated asset |
| [mobile/wireless-debugging-and-adb-reverse](mobile/wireless-debugging-and-adb-reverse.md) | M0 | The phone calls the laptop's backend at `localhost` through the ADB link |
| [mobile/a-ripple-needs-a-material-above-the-fill](mobile/a-ripple-needs-a-material-above-the-fill.md) | M2 | A press ripple hidden by a card's fill: where the Material must sit |
| [mobile/go-back-instead-of-pushing-a-copy](mobile/go-back-instead-of-pushing-a-copy.md) | M2 | Two screens that open each other: return to the open one, never push a copy |
| [mobile/network-image-with-a-fallback](mobile/network-image-with-a-fallback.md) | M2 | A logo from a URL: show the code while it loads, when it is missing or broken |
| [mobile/left-to-right-inside-arabic](mobile/left-to-right-inside-arabic.md) | M2 | `4-3-3` shows as `3-3-4` in Arabic: isolate left-to-right tokens |
| [mobile/arabic-plurals-in-arb](mobile/arabic-plurals-in-arb.md) | M2 | `{count} لاعب` is wrong for 1, 2 and 3: Arabic plurals as ICU `plural` branches |
| [mobile/name-an-icon-only-button-for-screen-readers](mobile/name-an-icon-only-button-for-screen-readers.md) | M2 | A one-glyph button needs a spoken name and its own tap action |
| [data/unknown-is-not-zero](data/unknown-is-not-zero.md) | N12 | A count we cannot prove is null, never 0 |
| [data/a-question-needs-a-reason-to-be-true](data/a-question-needs-a-reason-to-be-true.md) | data | Fame floor, complete data, no giveaway, rotate the templates: the filters in front of a generated question |
| [backend/server-ticker-and-seat-deadlines](backend/server-ticker-and-seat-deadlines.md) | N14 | Pure rules reschedule one flip ticker and scoped per-seat timers via `SCHEDULE` / `CANCEL` effects |
| [mobile/3d-flip-and-reduced-motion](mobile/3d-flip-and-reduced-motion.md) | N14 | `Transform` perspective `rotateY` swaps faces at 90°, counter-mirrors the front, and cross-fades under reduced motion |
| [mobile/test-commands-on-a-live-session](mobile/test-commands-on-a-live-session.md) | N15 | A frozen `BattleState` draws a screen but its taps never reach the fake socket: test commands on a live session |
| [mobile/one-phase-drives-every-view](mobile/one-phase-drives-every-view.md) | P3.1b | One `PredictionPhase` from status, predictable and kickoff; every card and section switches on it exhaustively |
| [mobile/a-box-without-child-has-no-height](mobile/a-box-without-child-has-no-height.md) | P3.1b | An empty `DecoratedBox` in a `Row` takes height 0; `CrossAxisAlignment.stretch` gives it the row's height |
| [mobile/image-disk-cache](mobile/image-disk-cache.md) | M2 | Eviction is not freshness; resize by width only; delete personal pictures at sign-out |
| [mobile/refetch-server-text-on-language-change](mobile/refetch-server-text-on-language-change.md) | M2 | Invalidate queries that hold server-translated text when the language changes |
| [data/commons-thumbnails](data/commons-thumbnails.md) | N5 | Wikidata P154 and a country's flag, Commons thumbnail URLs from the MD5 of the name, only standard widths, an override file for the rest |
| [database/growing-a-postgres-enum](database/growing-a-postgres-enum.md) | N8 | `ALTER TYPE … ADD VALUE` is quick and safe; a value cannot be used in the transaction that adds it; removing one means a new type |
| [backend/turn-based-board-game](backend/turn-based-board-game.md) | N16 | A pure rules class owns the board, legal moves and the trapped check; the runner only judges text, runs timers and builds snapshots |
| [backend/lazy-offering-rows-only-grow](backend/lazy-offering-rows-only-grow.md) | P3.1b | Offer matches on first read with idempotent inserts; rows only grow, so the first request does not matter |
| [backend/move-a-single-slot-under-lock](backend/move-a-single-slot-under-lock.md) | P3.1b | One weekly double: a primary key per week, `FOR UPDATE`, insert-or-relock, and the database clock for the old match |
| [backend/show-less-judge-with-more](backend/show-less-judge-with-more.md) | N15 | Show a subset on the card, keep the full truth on the server to judge |
| [backend/never-take-a-url-others-will-load](backend/never-take-a-url-others-will-load.md) | M2 | The client may not choose a URL that other players' phones fetch |
| [backend/accept-an-upload-safely](backend/accept-an-upload-safely.md) | M2 | Decode, rebuild and rename an upload; cap the size while reading |
| [database/wikidata-qualifiers](database/wikidata-qualifiers.md) | N16 | Qualifiers (`pq:P1351`, `pq:P1350`) hang league goals and appearances on one club spell; filter missing or impossible values before summing |
| [mobile/consume-keyboard-insets-once](mobile/consume-keyboard-insets-once.md) | M2 | Only one layer should subtract `viewInsets.bottom`, then call `MediaQuery.removeViewInsets` for descendants |
| [devops/single-process-paas-and-custom-ca-tls](devops/single-process-paas-and-custom-ca-tls.md) | Ops | Combine API + worker inside a 512 MB PaaS container and strip `sslmode` when passing a custom CA cert to `pg` |
| [devops/build-in-ci-stream-to-small-vm](devops/build-in-ci-stream-to-small-vm.md) | Ops | Build the Docker image in CI, stream it over SSH to a 1 GB VM, swap only `backend`, and check HTTPS readiness |
| [backend/score-the-current-state](backend/score-the-current-state.md) | P3.2 | The job reads the latest state and writes absolute rows per version; newer versions supersede older ones |
| [database/stale-run-guard](database/stale-run-guard.md) | P3.2 | Advisory lock per key + "a newer version is already written" check, so a slow run cannot overwrite a newer one |
| [backend/short-lived-cache-with-one-lookup](backend/short-lived-cache-with-one-lookup.md) | H1 | A per-instance TTL cache whose concurrent readers share one lookup |
| [database/partial-index-for-live-rows](database/partial-index-for-live-rows.md) | H1 | An index that holds only the unpublished outbox rows, so it stays as small as the backlog |
| [mobile/rebuild-only-when-the-value-changes](mobile/rebuild-only-when-the-value-changes.md) | H1 | `ServerClockSelector` and scoped tickers: rebuild only the widgets that show time, only when the shown value changes |
| [mobile/debounce-saves-and-ignore-stale-responses](mobile/debounce-saves-and-ignore-stale-responses.md) | H1 | One save after the taps stop, request numbers so an old answer never overwrites a newer pick, a top notice on failure |
| [redis/leaderboard-rank-index](redis/leaderboard-rank-index.md) | H2 | Ranks from a rebuildable sorted set; Postgres stays the truth |
| [backend/voiding-with-supersession](backend/voiding-with-supersession.md) | P3.3 | Take prediction points back by superseding the ledger rows |
| [mobile/keep-the-tree-shape-so-state-survives](mobile/keep-the-tree-shape-so-state-survives.md) | M2 games UX 2 | Same wrapper, same position: a game screen keeps its state when a strip opens or the battle ends |
| [mobile/hold-a-value-back-while-it-flies](mobile/hold-a-value-back-while-it-flies.md) | M2 games UX 2 | The bar shows the server's score minus the points still flying, so it counts up when they land |
| [data/rank-candidates-by-fame-not-size](data/rank-candidates-by-fame-not-size.md) | M2 games UX 2 | Grid candidates by their players' summed popularity; one share per kind of column |
| [mobile/moments-from-the-difference-of-two-states](mobile/moments-from-the-difference-of-two-states.md) | M2 games UX 3 | Haptics and pops fire once per server change, from `didUpdateWidget` and keys, never from `build` |
