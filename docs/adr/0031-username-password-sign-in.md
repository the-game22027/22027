# ADR-0031: Username + password sign-in beside Google, Facebook and X; no Sign in with Apple

- **Status:** Accepted
- **Date:** 2026-11-28
- **Related:** DEC-26, DEC-48, DEC-49, DEC-92, ADR-0012 (partly superseded), ADR-0008, 04-auth.md, K-08, K-10, K-12

## Context
ADR-0012 made sign-in social only (Google, Facebook, X) and rejected email + password. The product owner now fears that many players will not sign up through a social account, and wants a way in that needs nothing but a name and a password. Constraints stay: zero budget (no SMS, no paid mail), one `users.id` per person, the session machinery of ADR-0008 (JWT access tokens, rotating refresh tokens) unchanged.

Phone and email as login names were considered first. Both are unverifiable without a paid or mail-sending service (an unverified number or email can be typed by anyone, so it cannot be trusted for recovery), so the product owner chose the username alone.

## Decision
1. **A fourth way in: username + password.** `POST /v1/auth/register {username, password}` and `POST /v1/auth/login {username, password}` return the same `AuthTokens` as the social routes. Google, Facebook and X stay.
2. **The username is the login name:** unique (case-insensitive, `user_profiles.username`, Citext), format from DEC-49. The display name stays a separate, free text.
3. **Passwords:** stored only as an argon2id hash in a new table `password_credentials` (owned by `auth`). Length rule, lockout and rate limits are configuration (DEC-92). Every login failure answers one `INVALID_CREDENTIALS`, with equal work whether or not the username exists.
4. **Email is optional and comes later (phase 2):** an optional, *verified* email on the account, used only to reset a forgotten password, behind a `MailSender` port (development: log/Mailpit; production: optional free SMTP). Until phase 2 there is **no password recovery**: a player who forgets the password can only get back in through a linked social identity. The apps say so when the account has none.
5. **No phone number, no OTP** (ADR-0012 stays valid on this point).
6. **No Sign in with Apple** (DEC-48 decided, product owner 2026-11-28). The risk for the iOS release is recorded under K-12.

## Alternatives considered
| Option | Why not |
|---|---|
| Email, phone or username + password (the first plan) | Unverified phone/email are open to impersonation and give no real recovery; needs parsing, `libphonenumber`, two more providers for little gain |
| Required email on sign-up | Needs mail sending and verification before the first sign-in; slows sign-up |
| Social sign-in only (ADR-0012) | Players without or unwilling to use a social account cannot join |
| Magic link / email code instead of a password | Needs mail sending from day one |
| Sign in with Apple | Product owner chose not to build it |

## Consequences
+ Anyone can join with two fields; no vendor, no cost.
+ Small code: one table, two endpoints, reuse of `SignInService`, sessions and rate limiting.
− **Passwords bring credential stuffing back** (`04-auth.md` §9 is updated): argon2id behind a concurrency limit, limits per username + IP, and lockouts that skip a known device (so a stranger cannot lock the owner out) are mandatory (`04-auth.md` §3.6).
− **No recovery in phase 1.** Mitigation: encourage linking a social identity; phase 2 adds verified email + reset.
− Second accounts are as cheap as with social sign-in (K-10); mitigations from ADR-0012 still apply.
− `409 USERNAME_TAKEN` reveals that a username exists; accepted, limited by rate limits.
− **K-12 / App Store guideline 4.8:** an iOS app that offers Google, Facebook or X must also offer an equivalent privacy-focused login. Whether username + password counts is Apple's review decision, not ours. If the iOS review rejects it, the options are Sign in with Apple (reverse DEC-48) or dropping social sign-in on iOS.
− Revisit if: sign-up conversion shows most players use only one method, or abuse of the monthly prize grows.
