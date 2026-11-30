# Render what the server sent
> The app draws the fields it receives and never works out the rest: hidden data is hidden by the server, not by the UI.

**Problem:** RADAR shows the rival's guesses as colours only. If the server sent their name and values and the app hid them, anyone with a proxy could read them. If the app computed the tile colours, a modified client could cheat.

**How:**
- The server builds a different payload per viewer: your reading has `entity`, `value`, `arrow`; the rival's has `axis` and `state` only.
- The model keeps those fields nullable (`RadarGuess.entity`, `RadarTile.value`); the widget prints what is there and nothing else.
- A reading replayed after a resync is ignored by `guessNo`, so the reducer stays idempotent.
- The hunt clock is the server's `huntDeadlineAt` read through the server clock, never `DateTime.now()`.

**In our code:** `games/radar/domain/models/radar_tile.dart`, `radar_reducer.dart`, `presentation/widgets/radar_tile_cell.dart`, `test_live/radar_battle_live_test.dart` (asserts the rival's tiles have no value).

**Watch out:** a nullable field is not a hiding mechanism. The live test checks the payload the backend really sends, not only the widget.

**Check yourself:** why does `hideCard` update the round itself after the ack instead of waiting for `radar:hidden`?
<details><summary>Answer</summary>The event may arrive after the ack (or before the screen listens); showing your own accepted command at once avoids a flash of "not hidden". The later event only adds the same player to `hiddenBy`.</details>
