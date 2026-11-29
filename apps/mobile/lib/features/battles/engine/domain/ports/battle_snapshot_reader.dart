import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';

/// Turns a `battle:snapshot` into the whole battle state (`WEBSOCKET.md` §6). A port, because
/// reading a snapshot needs every game's module (data), which the view model must not import.
typedef ReadBattleSnapshot =
    BattleState Function(
      BattleState state,
      Object? snapshotJson, {
      String? viewerUserId,
    });
