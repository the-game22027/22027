# ADR-0043: Build for several instances and 300k players now, not after a measured bottleneck

- **Status:** Accepted
- **Date:** 2026-12-11
- **Related:** ADR-0001, ADR-0006, ADR-0013, 03-workflows.md §5 and §3, 06-cross-cutting.md §2, CLAUDE.md §2.2

## Context
ADR-0001 and CLAUDE.md §2.2 allowed no distributed real-time setup "until a measured bottleneck justifies it", and 06 §2.2 delayed each scaling step until a metric demanded it. The product owner set the target on 2026-12-11: hundreds of thousands of players, launched from a high-traffic X account, so traffic can jump in one evening. At that size two paths in the code fail before any metric warns us:

- **Leaderboard ranks.** A rank is `1 + count(rows with more points)`. For a player at rank 200,000 that reads 200,000 index entries, and a page of 50 rows does it 50 times (about 10 million entries per request). The projection also upserts row by row: one big match is about 800,000 queries.
- **Battles live in one process's memory** (`BattleEngine.live`, a `Map`). A deploy or crash ends every running battle, one process cannot hold the sockets of a big evening, and a second instance cannot see the first one's battles.

## Decision
Build for horizontal scale now, still as one modular monolith (ADR-0001 otherwise stands):

1. **Leaderboards.** Postgres stays the truth (ledger → `leaderboard_entries`). The projection writes in bulk (`INSERT … SELECT unnest … ON CONFLICT`). After each commit it writes the same absolute totals into a Redis sorted set per period (`ZADD`, never `ZINCRBY`), which serves ranks (`ZCOUNT`, O(log N)) and pages (`ZREVRANGE`). The order inside equal points is encoded in the member, so tie-breakers (DEC-23) need no score packing. A rebuild command recreates a period from Postgres, and an hourly job compares both and repairs drift. Losing Redis loses speed, never data.
2. **Battles on 2+ API instances.** Each battle has one owner instance holding a Redis lease (`ownerInstanceId`, heartbeat). The Socket.IO Redis adapter lets any instance reach any room; a player's command is forwarded to the owner over Redis. The battle state is checkpointed after every round, so another instance takes over an expired lease and resumes from the last round. On `SIGTERM` an instance stops taking new battles, finishes or hands over its own, then exits (rolling deploys, 2+ instances).
3. **Matchmaking** lives entirely in Redis and pairs players in one Lua script, so a player is never put in two battles.
4. **Every design and review** is judged at ~300k players and peak evening concurrency (load tests with k6 for leaderboard reads, scoring bursts and 10k sockets).

## Alternatives considered
| Option | Why not |
|---|---|
| Keep "scale when measured" | The failure arrives with the launch traffic, faster than we can rebuild the engine |
| Redis as the primary leaderboard store | Second source of truth; `ZINCRBY` is not idempotent on retries; prizes need a durable ledger |
| Periodic `rank()` window over the table | Rewrites hundreds of thousands of rows per refresh (WAL, locks) and ranks lag |
| Sticky sessions only, no adapter | Two matched players often land on different instances; their events must cross instances anyway |
| Battle state fully in Redis on every action | More round trips per answer; a checkpoint per round is enough to resume |

## Consequences
+ Ranks cost O(log N) at any board size; deploys no longer end running battles; the API scales by adding instances.
− More moving parts: leases, command forwarding, a rebuild path and a drift check, each needing integration and load tests.
− Development stays free (one instance works unchanged; Redis is already required); production needs 2+ API instances.
- Revisit if one module (likely `battles`) needs its own deploys: extract it along its public interface (06 §2.2 step 7).
