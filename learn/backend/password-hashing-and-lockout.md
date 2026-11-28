# Password hashing and lockout
> Store a slow, salted hash, never the password; answer every failure the same way; count wrong guesses under a row lock.

**Problem:** username + password sign-in (ADR-0031) makes the database a target. If it leaks, the stored values must be useless, and a bot must not be able to guess passwords all day.

**How:**
- **argon2id** hashes slowly and needs lots of memory, so guessing at scale is costly. The salt and the settings live inside the hash string, so `verify(hash, password)` needs nothing else.
- **One error for every failure** (`INVALID_CREDENTIALS`), and when the name does not exist we still verify a dummy hash. Otherwise the answer or its timing tells an attacker which names exist.
- **Lockout:** after N wrong passwords the account answers `429` for a while. The count is changed inside a transaction with `SELECT … FOR UPDATE`, so ten parallel guesses are counted ten times, not once.
- Hash **before** opening the transaction: it takes ~100 ms and should not hold a database connection.

**In our code:** [argon2-password-hasher.ts](../../apps/backend/src/modules/auth/infrastructure/argon2-password-hasher.ts), [password-sign-in.service.ts](../../apps/backend/src/modules/auth/application/password-sign-in.service.ts), rules in [login-lockout.ts](../../apps/backend/src/modules/auth/domain/login-lockout.ts).

**Watch out:** lockout lets anyone lock someone else's account by guessing wrong on purpose. We accept it (the lock is 15 minutes); a CAPTCHA or per-device counting would be the next step.

**Check yourself:** why is `bcrypt`/`argon2` better than SHA-256 for passwords?
<details><summary>Answer</summary>SHA-256 is built to be fast, so a GPU tries billions of guesses a second. Password hashes are built to be slow and memory-hungry on purpose.</details>
