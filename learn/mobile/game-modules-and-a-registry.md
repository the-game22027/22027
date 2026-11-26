# Game modules and a registry (the engine knows no game)
> Each game is a folder that plugs into the engine through one small contract. One list, the registry, is the only code that knows every game.

**Problem:** the old battle code had one 2,954-line parser and one reducer `switch` over 13 games, and it guessed the game from payload keys (`containsKey('pots')`). Every new game touched the shared files, and a wrong guess parsed one game's event as another's.

**How:**
- A game gives the engine a `GameModule`: its `gameType`, its event names, and three functions: read `round:start`, read its other events, read its round in a snapshot. The registry lists the modules. `round:start` and snapshots are routed by `gameType`, other events by name.
- **Events apply themselves.** Every game event extends `GameRoundEvent` and implements `applyTo(round, context)` by calling its own pure reducer. The engine reducer only does `event.applyTo(...)`: polymorphism instead of a `switch` per game.
- **Commands come in as extensions.** `extension HighPressActionsOfSession on BattleSessionViewModel` sits in the game's folder, so `session.highPress.stack(id)` works while the view model imports no game.
- **Ports keep the layers clean.** The game's actions get a `RoundCommandSender`, not the view model, and the view model gets the snapshot reader through a provider, not from `data/` ([layers-and-ports](../architecture/layers-and-ports.md)).

**In our code:** [game_registry.dart](../../apps/mobile/lib/features/battles/games/game_registry.dart), [game_module.dart](../../apps/mobile/lib/features/battles/engine/data/parsers/game_module.dart), [game_round_event.dart](../../apps/mobile/lib/features/battles/engine/domain/events/game_round_event.dart), [high_press_actions.dart](../../apps/mobile/lib/features/battles/games/high_press/presentation/actions/high_press_actions.dart), the same idea on the server in [one-runner-per-mechanic](../architecture/one-runner-per-mechanic.md). The live check does it too: `test_live/moves/live_moves.dart`.

**Watch out:**
- With no sealed type across games, the compiler cannot see a missing game. [game_registry_test.dart](../../apps/mobile/test/features/battles/games/game_registry_test.dart) checks one module per `GameType` and one parser per event name.
- An extension adds methods, not state: keep the state in the round, which only the server's events change.

**Check yourself:** adding HIGH_PRESS needed one line outside its folder. Which one, and why is that the goal?
<details><summary>Answer</summary>`highPressModule` in the registry list (plus its `GameType` code). Nothing in the engine changed, so a new game cannot break an old one.</details>
