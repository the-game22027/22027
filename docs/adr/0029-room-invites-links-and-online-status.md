# ADR-0029: Room invites in the app, room links, and friends' online status

- **Status:** Accepted
- **Date:** 2026-11-27
- **Related:** DEC-90, DEC-91; `03-workflows.md` §3.6; `01-modules.md` §2.8, §2.12; `api/API.md` §6.7; `api/WEBSOCKET.md` §1, §4.2

## Context
A room can only be joined by typing its code (P8a). Asking a friend to join means copying six letters into another app and having the friend type them back. The product owner (2026-11-27) asked for three things, in this order: invites sent from inside the app (push notifications right after), a link that opens the room, hosted on GitHub Pages during development, and friends' online status with a setting to hide it.

Three constraints shape the design. Zero budget: no paid domain or push service is required. Module boundaries: `battles` already depends on `social` (block checks), so `social` cannot read anything from `battles`. A single API instance (ADR-0001).

## Decision
- **Every path ends in the same join.** A link and an accepted invite both call `POST /v1/battle-rooms/join {code}`, so the seat lock, the block check and the rate limit stay in one place. A link holds only the code, never a user id or a token.
- **Links:** `https://<links host>/r/<code>`. The host is configuration on both sides, and `BattleRoom.inviteUrl` is built by the server. During development the host is the organization's GitHub Pages site (`the-game22027.github.io`): free, HTTPS, and it can serve `/.well-known/assetlinks.json` (Android App Links) and `apple-app-site-association` (iOS universal links, once there is an Apple developer team). A `404.html` page is the fallback for a friend without the app.
- **Invites are rows, owned by `battles`:** `battle_room_invites` (`PENDING`, `ACCEPTED`, `DECLINED`, `EXPIRED`). Only friends can be invited. Delivery in step one is the WebSocket user channel (`room:invite`), and a list endpoint covers an invitee who had the app closed. The send also writes the outbox event `RoomInviteSent`, so step two (push through Firebase Cloud Messaging, free) is only a new consumer.
- **Online status lives in `social`, in Redis only.** The `battles` gateway reports socket connects and disconnects to `PresenceFacade` over the existing `battles → social` edge. `social` answers `GET /v1/me/friends/online` and reads the hide setting from `users` (`user_privacy_settings.show_online_status`). Statuses: `ONLINE` and `OFFLINE` only. Nothing is pushed live; the app fetches the list when the invite sheet opens.
- **The app keeps its socket open in the foreground**, not only on battle screens, because both invites and online status need it.

## Alternatives considered
- **A new `presence` module.** It works, but it is a module with one Redis set and two callers. `social` already answers "who are my friends", and the needed edge already exists.
- **Presence inside `battles`.** `social` (or a friends endpoint) would have to read from `battles`, which creates a cycle with `battles → social`.
- **A custom URL scheme (`thegame://room/…`) instead of an https link.** It is free and needs no site, but WhatsApp and X often do not make it tappable, and there is no fallback page when the app is missing.
- **Invites only as socket events, with no table.** Simpler, but an invitee who had the app closed would miss them, and push in step two would need a store anyway.
- **Push in step one.** It needs Firebase projects per flavor, device tokens, and permission prompts. The owner chose in-app delivery first.

## Consequences
+ One join path: links and invites need no new seat, block or rate-limit logic.
+ Push notifications later add a consumer and a device-token table, without changing the invite flow.
+ No new module and no new dependency edge.
− An invite reaches only a player with the app open until step two.
− An open socket in the foreground costs a heartbeat every 25 s. The app closes it in the background.
− GitHub Pages serves an organization site only from a public `the-game22027.github.io` repository. It holds only static files, and moving to a paid or own domain later is a config change plus a new `assetlinks.json` host.
− With several API instances, the presence sets need one set per instance and a cleanup on instance death (not needed under ADR-0001).
