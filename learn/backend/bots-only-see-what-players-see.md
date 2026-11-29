# Bots only see what players see
> A bot that reads hidden state is a cheat, even when it "only" uses it to narrow a guess.

**Problem:** the server knows every answer, and the bot runs inside the server. When VAULT answers grew past one digit, the first bot fix guessed from "a 10-number window around the true answer". It looked like guessing, but every guess was built from the answer: the bot opened a two-digit slot in ~5 tries while a human faced 100.

**How:**
- Write the bot's inputs down: what the player's screen shows (the question text, its template, leaks, try counts) plus the bot's own *chance* to know (its profile). Nothing else.
- Make it structural: `buildVaultBotGuesses(template, random)` takes no answer parameter, so it **cannot** peek; a reviewer sees that from the signature alone.
- Guess like a fan: the plausible range for that kind of question (1–30 for shirt numbers, 0–9 for goals), shuffled with the battle seed so a replay matches.
- Out of guesses? Give up. Falling back to the true answer (`pool.pop() ?? answer`) is the same cheat in disguise.

**In our code:** [vault-bot.ts](../../apps/backend/src/modules/battles/domain/bots/vault-bot.ts), its use in [vault-round-runner.ts](../../apps/backend/src/modules/battles/application/rounds/vault-round-runner.ts), ADR-0026.

**Watch out:** "knowing" is allowed when it is a dice roll from the profile (`knowsAnswerByDifficulty`): that models a fan who knows the fact. Using the answer to *shape* a guess is not.

**Check yourself:** the bot may read the answer to decide it "knows" a slot. Why is that fair, when using it to build a guess range is not?
<details><summary>Answer</summary>Knowing is decided by a random roll against the profile's chance, the same for every answer; a guess range built around the answer makes the bot right far more often than its profile says, for free.</details>
