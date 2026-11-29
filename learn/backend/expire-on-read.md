# Expire on read
> Store when something ends, and let every read ignore what is past that time, instead of running a timer to end it.

**Problem:** a room invite lives 15 minutes. A timer per invite is lost on every restart, and with thousands of invites it is thousands of timers; a sweeper job is one more moving part that can lag or crash.

**How:**
- Save `expires_at` with the row; every query adds `expires_at > now` (and the room still in its lobby), so an old invite is simply not there.
- The row's status is tidied later, at a moment we touch it anyway: before a new invite to the same room, overdue `PENDING` rows become `EXPIRED`, so the partial unique index lets the new one in.
- Events that must reach a screen now (the room closed) still get an event: `room:invite-cancelled`. Time-based endings need none, because the app shows `expiresAt`.

**In our code:** `findWaitingInvitesOfInvitee` and `expireOverdueInvitesOfRoom` in [prisma-room-invite.repository.ts](../../apps/backend/src/modules/battles/infrastructure/prisma-room-invite.repository.ts). Test: `drops an expired invite from the list, and the same friend can be invited again` in [room-invites.e2e-spec.ts](../../apps/backend/test/e2e/room-invites.e2e-spec.ts).

**Watch out:** every read path must apply the same filter, or one screen shows an invite another one hides. Keep the filter in one repository method. A unique index over "pending" rows still sees expired-but-unmarked rows: mark them before inserting.

**Check yourself:** why do rooms use a timer for idle close, but invites do not?
<details><summary>Answer</summary>Closing a room must happen even when nobody asks: connected members need `room:closed` and their activity guards released. An expired invite needs no action from the server; it only has to stop showing, which a read can decide on its own.</details>
