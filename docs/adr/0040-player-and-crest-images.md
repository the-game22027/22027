# ADR-0040: Images are cached on the device, and only the server decides a player's photo URL

- **Status:** Accepted
- **Date:** 2026-12-07
- **Related:** ADR-0019 (profile data), ADR-0030 (core components); API §6.2

## Context
The app drew crests with `Image.network` (no disk cache, so every start downloaded them again) and never drew player photos. `PATCH /v1/me` accepted any `https` URL as `avatarUrl`; drawing it would have let one player put any picture on every other phone, or point it at their own server and collect IP addresses.

## Decision
- `PATCH /v1/me` accepts `avatarUrl: null` only. A URL is written by the server from a verified sign-in identity (today Google's `picture`).
- The app caches images on disk with `cached_network_image` and `flutter_cache_manager`: one cache for crests, one for player photos, `https` only. The photo cache is emptied when the session ends.
- One widget, `AvatarPhoto`, draws a player's photo; each caller passes its own initials as the fallback.
- No object storage and no avatar upload yet.

## Alternatives
- **Allow-list of image hosts on `PATCH`:** still lets a player pick any picture hosted there.
- **Our own object storage now** (copy crests, upload avatars): needed once players upload photos, which also needs report, block and moderation. That is not decided. MinIO, the usual local stand-in, is no longer published.

## Consequences
+ Crests and photos load once and show offline.
− Photos and crests still come from third-party hosts, so a host can remove or change them. Freshness follows that host's `Cache-Control`.
− SVG crests are drawn by `flutter_svg` and are not cached on disk.
− `sqflite` joins the native dependencies (the cache index).
