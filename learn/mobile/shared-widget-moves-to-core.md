# A widget two features need moves to core
> Features never import each other. When a second feature needs a widget, the widget moves down to `core/` and takes plain values, not the first feature's models.

**Problem:** the Squad (feature `social`) had to show vault and thread as the same card as the play home (feature `battles`). Importing `battles/.../game_card.dart` from `social` breaks the feature rule (`test/architecture/import_rules_test.dart` fails).
**How:**
- Move the widget to `lib/core/design/games/` with `git mv`, so history follows the file.
- Cut its ties to the old feature: `GameCard` used to look up its own name and seats in the battles catalog. Now the caller passes `name` and `seatsLabel` as strings; each feature fills them from what it owns.
- What every feature can use stays inside the widget (the hook comes from the ARB strings, which are app-wide).
- The trade-off: the caller writes two more arguments. In return the card has one look everywhere, and a fix lands in both screens at once.

**In our code:** [game_card.dart](../../apps/mobile/lib/core/design/games/game_card.dart), callers [play_games_grid.dart](../../apps/mobile/lib/features/battles/arena/presentation/widgets/play_games_grid.dart) and [squad_group_games_section.dart](../../apps/mobile/lib/features/social/presentation/widgets/squad_group_games_section.dart).
**Watch out:** a test that taps a card far down a list must `ensureVisible` it first; cards with scenes are taller, and a widget built in the cache area can still be off screen.
