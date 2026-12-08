# ADR-0042: Every player says «نكمل» before the next round

- Status: Accepted (2026-12-08)
- Decision: DEC-107

## Context

Rounds followed each other after a fixed pause (`engine.betweenRoundsMs`, 3 s in development). The product owner found it rushed: a player still reading a reveal was thrown into the next round, and nothing showed whether the other player was there. He asked for the PES behaviour: nobody moves on until both are ready, with a large timer.

## Decision

The engine holds after a `round:result` that does not end the segment and after a `segment:end` that does not end the battle (08 §2.5). It sends `battle:hold { nextRoundNo, deadlineAt, readyParticipantIds }`; each player answers `battle:continue`; the next step starts when every player still in the battle is ready, but not before the old pause, so reveals keep their time. At `deadlineAt` (`engine.continueTimeoutMs`) it starts anyway. Bots are ready at once; a player who left is not waited for.

The hold's arithmetic is a pure domain function (`battles/domain/continue-hold.ts`) with unit tests; `LiveBattle` only stores the hold, schedules its two timers and emits it. The rule is in the engine, not in a game's rules, so every game type gets it.

## Consequences

- One more client command and one more server event; the app shows the hold over every game's round result.
- A match can last up to `continueTimeoutMs` longer per round when a player walks away; the deadline bounds it.
- With `continueTimeoutMs` absent the old fixed pause stays, so existing tests and tools keep working.
