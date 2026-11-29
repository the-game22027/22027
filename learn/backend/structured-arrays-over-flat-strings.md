# Structured arrays over flat strings
> Send variable-width fields as a typed array (`answers: number[]`), never concatenated into one string (`"116230"`).

**Problem:** when VAULT answers were single digits `0–9`, `"7653"` mapped cleanly to four slots. Once an answer can be two digits (like shirt `#11`), `"116230"` is ambiguous (`[11, 6, 23, 0]` vs `[1, 16, 23, 0]`), and telling the client the total string length leaks how many answers are two-digit.

**How:**
- Wire payloads carry `answers: number[]` — one integer per slot, validated at the gateway with Zod (`int`, `0..9999`) and checked against `slots` in domain rules.
- Domain comparison checks `answers.length === expected.length` and compares slot by slot (`answer === expected[index]`), so `[1, 16, 23, 0]` can never collide with `[11, 6, 23, 0]`.
- `round:start` sends only `slots: 4` (never digit counts per slot), so players learn nothing about answer width until a slot leaks or the round ends.

**In our code:** [battle-commands.ts](../../apps/backend/src/modules/battles/presentation/battle-commands.ts), [vault-rules.ts](../../apps/backend/src/modules/battles/domain/games/vault-rules.ts), and [battle_session_controller.dart](../../apps/mobile/lib/features/battles/application/battle_session_controller.dart).

**Watch out:** a string-joined display form like `answers.join('-')` is fine for logs or human audit trails, never as the wire input or equality key without a delimiter rule.

**Check yourself:** why couldn't we keep `code: string` and just pad every answer to 2 digits (e.g. `"06"`)?
<details><summary>Answer</summary>Padding assumes a hard 2-digit ceiling (breaking 3-digit answers or forcing another format change later) and couples every client's input parser to leading-zero rules instead of letting JSON carry integers directly.</details>
