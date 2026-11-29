# Password hashing and lockout
> Store a slow, salted hash, never the password; answer every failure the same way; lock out the guesser, not the owner.

**Problem:** username + password sign-in (ADR-0031) makes the database a target, and usernames are public: anyone can type wrong passwords for any player.

**How:**
- **argon2id** hashes slowly and needs memory, so guessing at scale is costly. The salt and settings live inside the hash string, so `verify(hash, password)` needs nothing else, and old hashes keep working when the settings change (we rehash on the next good login).
- **One error for every failure** (`INVALID_CREDENTIALS`), and a dummy hash when the name does not exist.
- **Known device** (OWASP "device cookie"): a good login gives the app a random token. Next time, a login with that token is judged only by its own wrong guesses, so a stranger locking "the account" only locks devices without a token. Strangers are also counted per username + IP (Redis) and all together (database row, under `SELECT … FOR UPDATE`).
- **Slow on purpose has a cost for us too:** argon2 runs on libuv's thread pool (4 threads), shared with file reads and DNS. We measured a file read taking 1.2 s behind 40 queued hashes, so a limiter lets 2 run, 20 wait, and answers `429` past that.

**In our code:** [argon2-password-hasher.ts](../../apps/backend/src/modules/auth/infrastructure/argon2-password-hasher.ts), [login-attempt-tracker.ts](../../apps/backend/src/modules/auth/application/login-attempt-tracker.ts), rules in [login-lockout.ts](../../apps/backend/src/modules/auth/domain/login-lockout.ts).

**Watch out:** a 401 on a signed-in route makes our app sign out (it thinks the session ended). A wrong *current* password on "change password" is therefore a 403.

**Check yourself:** why is argon2 better than SHA-256 for passwords, but SHA-256 fine for the known-device token?
<details><summary>Answer</summary>SHA-256 is fast, so a GPU tries billions of guessed passwords a second. The device token is 256 random bits: there is nothing to guess, so a fast hash is enough.</details>
