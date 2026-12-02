# Clamp for display, never for rules
> A control may keep a number inside what is sensible to show. The server still judges the number, and its refusal is what the player sees.

**Problem:** the AUCTION bid stepper needs a start number and − and + buttons. The legal range (above the current bid, at most the list's size) is a rule of `08` §11.1.

**How:**
- `_draftFor` in `auction_screen.dart` starts the stepper one above the current bid, and keeps it between that and the list size, so the buttons never show a number that is obviously wrong.
- It is not validation. A bid is still sent as typed, and the server answers `BID_TOO_LOW` or `BID_TOO_HIGH` if the state moved meanwhile (the rival raised while you tapped).
- The minimum opening bid and the all-in points come from the battle's public config (`AuctionSettings`), not from constants, because they are open decisions (DEC-76).

**In our code:** `games/auction/presentation/views/auction_screen.dart` (`_draftFor`), `widgets/auction_settings.dart`, `widgets/auction_bid_controls.dart`.

**Watch out:** do not disable "bid" from the app's own idea of the rules. If our copy of the rule is wrong or stale, the player is blocked for no reason; a server refusal is always right.

**Check yourself:** why is the stepper's floor not kept in the domain round?
<details><summary>Answer</summary>The floor is only where the control starts; it changes with every bid event and means nothing to the server. The round keeps what the server said (the bids); the screen derives the starting number from it.</details>
