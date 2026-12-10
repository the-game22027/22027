# Arabic plurals in ARB (ICU `plural`)
> `{count} لاعب` reads fine for 15 and wrong for 1, 2 and 3: Arabic changes the word by number.

**Problem:** English has two forms (1 player / 5 players). Arabic has six plural categories: `zero`, `one`, `two`, `few` (3–10), `many` (11–99) and `other` (100+). One fixed string is wrong for most counts.

**How:** write the message as an ICU `plural` and let `intl` pick the branch at runtime:

```json
"roomRoundsCount": "{count, plural, =1{جولة واحدة} =2{جولتين} few{{count} جولات} other{{count} جولة}}"
```

- `=1` and `=2` are exact matches: Arabic says "جولتين", never "2 جولات".
- `few` (3–10) takes the broken plural (`جولات`); `many` and `other` take the singular (`{count} جولة`), so a missing `many` falls back to `other` correctly.
- Every name the old string used must still be in **every** branch. Dropping `{name}` compiles fine and silently removes the subject from the sentence (it happened to `vaultRivalTries`).
- English only needs `=1` and `other`.

**In our code:** [app_ar.arb](../../apps/mobile/lib/l10n/app_ar.arb) (`roomRoundsCount`, `auctionListCount`, `vaultRivalTries`); `flutter gen-l10n` turns each into a method with an `int count`.

**Check yourself:** Why does `{count} لاعيبة` belong in `few` and not in `other`?
<details><summary>Answer</summary>Arabic uses the plural noun only for 3 to 10; from 11 on the counted noun goes back to the singular (`15 لاعب`).</details>
