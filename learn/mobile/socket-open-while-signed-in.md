# One socket for the whole signed-in app
> Real-time features only work if somebody opened the socket. Tie it to the session, not to one screen.

**Problem (2026-11-30, two phones):** a room looked dead. The host never saw who joined, the start did nothing, an invite never showed, and guests stayed in a room the host had closed. The server sent every event, but the app opened the battle socket only on the random-match search screen. A player who went straight to a room had no socket.

**How:**
- `foregroundBattleSocketProvider` listens to the session: signed in → `connect()`, signed out → `disconnect()`. An `AppLifecycleListener` connects again when the app comes back to the foreground.
- The root widget watches it, so it lives as long as the app, above every route. A provider on a screen dies with the screen, and `context.go` can remove a whole branch.
- `connect()` does nothing on an open socket. Otherwise the status would flip to "connecting" and stay there, because no new `onConnect` comes.
- Events sent while the socket was down are gone. On every connect the lobby sends `room:resync`, and the invites are loaded again over REST.

**In our code:** [foreground_battle_socket.dart](../../apps/mobile/lib/features/battles/engine/presentation/view_models/foreground_battle_socket.dart), [battle_session_view_model.dart](../../apps/mobile/lib/features/battles/engine/presentation/view_models/battle_session_view_model.dart), [room_lobby_live_test.dart](../../apps/mobile/test_live/room_lobby_live_test.dart).

**Watch out:** a test that calls `connect()` by hand proves the server works, not that the app opens the socket. The live test above opens it only through the provider.

**Check yourself:** a guest's phone loses Wi-Fi for ten seconds, and a third player joins meanwhile. How does the guest's member list catch up?
<details><summary>Answer</summary>Socket.IO reconnects on its own. The status turns `connected`, the session sends `room:resync`, and the snapshot replaces the room with the new member.</details>
