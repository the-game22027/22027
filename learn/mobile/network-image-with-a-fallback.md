# A network image with a fallback
> A logo from a URL can be missing, slow or broken; draw something useful in all three cases.

**Problem:** team crests and league emblems come from the provider's image host. A null URL, a slow phone network or a 404 would leave an empty circle in every match card.

**How:**
- One widget, `NetworkCrest`, takes the short code and the URL. No URL → the code on a disc.
- `Image.network(frameBuilder: …)`: until the first frame paints (`frame == null`), show the code disc. `loadingBuilder` is not enough: its first call has `progress == null` and would show the empty image.
- `errorBuilder` returns the same disc, so a broken URL looks like no URL.
- SVG URLs (some football-data.org crests) go through `SvgPicture.network` with the same placeholder and error builders.
- Widget tests get HTTP 400 for every image, so the fallback is what goldens draw: old goldens stay identical.

**In our code:** [network_crest.dart](../../apps/mobile/lib/core/design/components/network_crest.dart), [network_crest_test.dart](../../apps/mobile/test/core/design/components/network_crest_test.dart), [match_card_team_row.dart](../../apps/mobile/lib/core/design/components/match_card_team_row.dart).

**Watch out:** a new optional field in the contract (`emblemUrl?`) keeps an older server working; a required one makes the generated client reject every match from it.

**Check yourself:** Why is `emblemUrl` optional in the DTO although our server always sends it?
<details><summary>Answer</summary>During a rollout the app can meet a server that does not have the field yet; a required key would fail parsing of every match list.</details>
