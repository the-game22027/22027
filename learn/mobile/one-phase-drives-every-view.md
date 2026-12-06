# One phase drives every view
> Derive one small enum from the server's fields, then let every widget switch on it.

**Problem:** the match card asked "is it live? finished? else: predicted?". A match whose kickoff had passed while the server still said `SCHEDULED` (no update yet) fell into "else" and showed **Saved** forever. The details screen asked its own, slightly different questions, so the two screens disagreed.

**How:**
- One pure function turns the server's facts (`status`, `predictable`, `kickoffAt`) into a `PredictionPhase`: `open`, `locked`, `live`, `finished`, `postponed`, `calledOff`.
- Every view switches on that phase with an exhaustive `switch`: the card's pill and footer, the hero's status chip, the "your prediction" card, the section order. A new phase is a compile error everywhere it is not handled.
- The phase only *displays*. Locks and points stay with the server; the app shows what it sent (points `null` → "on the way").
- Bidi: mixing Arabic with `2-1` and `+3` can reorder them; wrap each part in `⁨…⁩` (first-strong isolate).

**In our code:** [prediction_phase.dart](../../apps/mobile/lib/features/home/presentation/view_models/prediction_phase.dart), [hub_match_card_footer.dart](../../apps/mobile/lib/features/home/presentation/widgets/hub_match_card_footer.dart), [match_details_sections_list.dart](../../apps/mobile/lib/features/home/presentation/widgets/details/match_details_sections_list.dart).

**Check yourself:** why is `locked` a phase of its own instead of reusing `live`?
<details><summary>Answer</summary>Nothing has come from the server yet: no score, no minute. Showing "live 0-0" would be a result the server never sent.</details>
