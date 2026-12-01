import 'dart:async';

import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/domain/ports/battle_socket_connection.dart';

/// The socket as a test controls it: received events are pushed in, sent commands recorded.
class FakeBattleSocketConnection implements BattleSocketConnection {
  final _events = StreamController<BattleServerEvent>.broadcast();
  final _statuses = StreamController<BattleSocketStatus>.broadcast();
  final List<(String, Map<String, Object?>)> sentCommands = [];
  int connectCount = 0;
  int disconnectCount = 0;

  /// Accepts every command; tests replace it to answer differently.
  BattleCommandResult Function(String event, Map<String, Object?> payload)
  answerCommand = (_, payload) =>
      BattleCommandAccepted({...payload, 'accepted': true});

  @override
  BattleSocketStatus status = BattleSocketStatus.disconnected;

  @override
  Stream<BattleServerEvent> get events => _events.stream;

  @override
  Stream<BattleSocketStatus> get statuses => _statuses.stream;

  @override
  void connect() => connectCount++;

  @override
  void disconnect() {
    disconnectCount++;
    changeStatus(BattleSocketStatus.disconnected);
  }

  @override
  Future<BattleCommandResult> sendCommand(
    String event,
    Map<String, Object?> payload,
  ) async {
    sentCommands.add((event, payload));
    return answerCommand(event, payload);
  }

  @override
  void dispose() {}

  void changeStatus(BattleSocketStatus newStatus) {
    status = newStatus;
    _statuses.add(newStatus);
  }

  void receive(String type, Object? payload) =>
      _events.add(parseBattleServerEvent(type, payload));

  List<String> get sentEventNames => [
    for (final (name, _) in sentCommands) name,
  ];
}
