# Never take a URL that other players' phones will load
> A URL stored for one user and fetched by many is an instruction to their devices.

**Problem:** `avatarUrl: "https://evil.example/p.png"` shows any picture to every friend and rival, and logs each viewer's IP address.
**How:**
- The client may only clear the field (`@Equals(null)`).
- The server writes the URL from a source it verified (the Google ID token).
- Uploads, when they come, are re-encoded and stored by us; the client never names the URL.
- `https` checks do not help: the attacker has a certificate too.

**In our code:** [update-me.dto.ts](../../apps/backend/src/modules/auth/presentation/dto/update-me.dto.ts), [update-me.dto.spec.ts](../../apps/backend/src/modules/auth/presentation/dto/update-me.dto.spec.ts).
**Watch out:** rows written before the fix keep their URL; check and clean them.
**Check yourself:** why is validating the URL's format not enough?

<details><summary>Answer</summary>A well-formed URL can still point anywhere; the problem is who chooses it, not how it looks.</details>
