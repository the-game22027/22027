# Show server UTC in the player's local time
> The server sends instants in UTC; the screen shows them in the device's timezone.

**Problem:** `parseServerTimestamp` returns a UTC `DateTime`, so reading `.hour` shows 12:30 to a player in Cairo for a 2:30 kickoff.
**How:**
- Keep UTC in models and for every comparison (`difference`, lock countdowns).
- Call `.toLocal()` only where the time is turned into text.
- Golden fixtures use local `DateTime(...)`, so the picture is the same in Cairo and on a UTC CI runner.
- Run the suite once with `TZ=UTC fvm flutter test` before you trust a golden that shows a time.

**In our code:** [matches_formatters.dart](../../apps/mobile/lib/features/home/presentation/widgets/matches_formatters.dart), [match_hero_center.dart](../../apps/mobile/lib/features/home/presentation/widgets/details/match_hero_center.dart), [parse_server_timestamp.dart](../../apps/mobile/lib/core/time/parse_server_timestamp.dart).
**Watch out:** the day a match falls on is also local: a 23:00 UTC kickoff is tomorrow in Cairo. The matches list still groups by UTC day.
**Check yourself:** why not convert to local time when parsing the JSON?

<details><summary>Answer</summary>Comparisons with the server's clock and the lock time stay exact in UTC; converting once at the edge of the screen keeps one source of truth.</details>
