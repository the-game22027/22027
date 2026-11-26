import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';

/// The `/battles` namespace as a transport: connect, receive parsed events, send commands
/// with an ack. An interface so the session logic is tested without a server.
abstract interface class BattleSocketConnection {
  Stream<BattleServerEvent> get events;
  Stream<BattleSocketStatus> get statuses;
  BattleSocketStatus get status;

  /// Connects with the current access token, read again on every reconnect attempt.
  void connect();
  void disconnect();

  /// Sends [payload] and waits for the ack. A command is never queued while disconnected:
  /// a buzz sent late is worse than no buzz.
  Future<BattleCommandResult> sendCommand(
    String event,
    Map<String, Object?> payload,
  );

  void dispose();
}
