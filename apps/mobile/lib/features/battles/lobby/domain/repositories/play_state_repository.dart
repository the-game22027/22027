import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/lobby/domain/models/play_state.dart';

/// The REST side of battles (API §6.7). Live play stays on the socket; these calls work
/// without one, for example to resume after a restart.
abstract interface class PlayStateRepository {
  /// What the player is doing now (`GET /v1/me/play-state`).
  Future<PlayState> fetchPlayState();

  /// Same as the socket's `matchmaking:join`; the match still arrives on the socket as
  /// `battle:found`. No [gameType] is the random match of segments; a game only where the
  /// server runs single-game queues (development).
  Future<MatchmakingTicket> joinMatchmaking([GameType? gameType]);

  /// A no-op when the player is not queued.
  Future<void> leaveMatchmaking();

  /// The signed-in player's user id, to find their seat in a battle they rejoin.
  Future<String> fetchSignedInUserId();
}
