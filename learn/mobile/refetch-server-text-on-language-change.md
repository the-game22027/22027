# Refetch server text when the language changes
> Text the server translated (league and team names) is stale the moment the app language changes.

**Problem:** the app switches to Arabic, but cached answers still say "UEFA Champions League".
**How:**
- Every request sends `Accept-Language` from the app's language.
- One provider listens to the language and invalidates every query whose answer holds server text.
- Riverpod refetches only what is on screen; the rest reloads when it is shown again.

**In our code:** [language_data_sync.dart](../../apps/mobile/lib/app/language_data_sync.dart), [request_headers_interceptor.dart](../../apps/mobile/lib/core/network/request_headers_interceptor.dart).
**Watch out:** a new provider that shows server text must be added to the list, or it stays in the old language.
**Check yourself:** why not wait for the profile `locale` to be saved before refetching?

<details><summary>Answer</summary>The header, not the saved profile, decides the language of an answer, so the refetch is right at once and does not wait on a second request.</details>
