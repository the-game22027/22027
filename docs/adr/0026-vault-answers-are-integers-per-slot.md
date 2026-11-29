# ADR-0026: A vault's answers are integers, one per slot

- **Status:** Accepted
- **Date:** 2026-11-25
- **Related:** DEC-78; `08-battle-games.md` §12; `api/WEBSOCKET.md` (`vault:try`, `vault:leak`, `round:start`, `round:result`); PR #108

## Context
`VAULT` (الخزنة, N3) was built with a 4-digit code: every question had a single-digit answer 0–9, the player sent `vault:try { code: "7222" }`, and the reveal carried the code as a string. That cap threw away most of the best facts: shirt numbers 10–99, finals with ten goals, long shootouts, title counts. The product owner lifted it on 2026-11-25.

A longer flat string cannot carry multi-digit answers safely: `"11231"` could be `[11, 2, 3, 1]` or `[1, 12, 31]`, and the string's length tells the opponent how many digits the answers have.

## Decision
- **One integer per slot.** A vault is 4 slots (up to `MAX_VAULT_QUESTIONS`), and each slot's answer is a non-negative integer up to `MAX_VAULT_ANSWER` (9999).
- **Protocol:** `vault:try { answers: number[] }` (one per slot); `round:start` and the snapshot carry `slotCount`, a number (named apart from LINEUP's `slots` list, so no client reads one as the other); `vault:leak { position, answer }`; the reveal's `code` is `number[]`.
- **One owner for the limits:** `question-bank` defines `MAX_VAULT_ANSWER` and `MAX_VAULT_QUESTIONS` and exports them on its public entry. The import validation, the gateway schema and the vault rules (through their config) use those constants; the Python generator keeps a mirror that import validation would catch if it drifted.
- **The bot guesses like a fan:** an unknown slot is guessed from the plausible range of its question's template (1–30 for a shirt number, 0–9 for goals and counts), never from values around the true answer. The template is public: the player reads the same question. Out of guesses, it gives up.

## Consequences
+ Far more and better facts per vault; slot boundaries are never ambiguous; nothing about an answer's width leaks before a leak or the reveal.
+ A guess no longer pays in practice: an unknown two-digit slot cannot be brute-forced inside a round under the 3/6/9 s lockout ladder. Knowing the facts is what opens vaults.
− More rounds end with nobody opening the vault when one slot is unknown to both players and leaks stop at 3. Whether leaks should reach the last slot is part of DEC-78 (still pending).
− A breaking protocol change: the mobile app and the WebSocket contract change with it (done in the same PR).
