import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;

import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/domain/ports/battle_socket_connection.dart';

/// Called with an event the app could not read: the server broke the contract, or the app
/// reads it wrong.
typedef UnreadableEventHandler =
    void Function(String eventName, Object? payload, FormatException error);

void _logUnreadableEvent(
  String eventName,
  Object? payload,
  FormatException error,
) => developer.log('ignored $eventName: $error', name: 'battles');

class SocketIoBattleConnection implements BattleSocketConnection {
  SocketIoBattleConnection({
    required String apiBaseUrl,
    required String? Function() readAccessToken,
    this.ackTimeout = const Duration(seconds: 10),
    this.onUnreadableEvent = _logUnreadableEvent,
  }) : _socket = socket_io.io(
         '$apiBaseUrl/battles',
         socket_io.OptionBuilder()
             .setTransports(['websocket'])
             .disableAutoConnect()
             .enableReconnection()
             // The token goes in the handshake auth, never in the URL (WEBSOCKET.md §1).
             .setAuthFn(
               (sendAuth) => sendAuth({'token': readAccessToken() ?? ''}),
             )
             .build(),
       ) {
    _socket
      ..onConnect((_) => _changeStatus(BattleSocketStatus.connected))
      ..onDisconnect((_) => _changeStatus(BattleSocketStatus.disconnected))
      ..onConnectError(_handleConnectError)
      ..onAny(handleServerEvent);
  }

  final socket_io.Socket _socket;
  final Duration ackTimeout;
  final UnreadableEventHandler onUnreadableEvent;
  final _events = StreamController<BattleServerEvent>.broadcast();
  final _statuses = StreamController<BattleSocketStatus>.broadcast();
  BattleSocketStatus _status = BattleSocketStatus.disconnected;

  @override
  Stream<BattleServerEvent> get events => _events.stream;

  @override
  Stream<BattleSocketStatus> get statuses => _statuses.stream;

  @override
  BattleSocketStatus get status => _status;

  @override
  void connect() {
    // A second connect on an open socket would show "connecting" for good: no new onConnect.
    if (_socket.connected) return;
    _changeStatus(BattleSocketStatus.connecting);
    _socket.connect();
  }

  @override
  void disconnect() {
    _socket.disconnect();
    _changeStatus(BattleSocketStatus.disconnected);
  }

  @override
  Future<BattleCommandResult> sendCommand(
    String event,
    Map<String, Object?> payload,
  ) async {
    if (!_socket.connected) {
      return const BattleCommandRejected(BattleCommandRejected.notConnected);
    }
    final Object? ack;
    try {
      ack = await _socket.emitWithAckAsync(event, payload).timeout(ackTimeout);
    } on TimeoutException {
      return const BattleCommandRejected(BattleCommandRejected.noAck);
    }
    if (ack is! Map) {
      return const BattleCommandRejected(BattleCommandRejected.noAck);
    }
    final ackJson = ack.cast<String, Object?>();
    // time:sync acks carry no `accepted`; every other command does.
    if (ackJson['accepted'] == false) {
      final data = ackJson['data'] is Map
          ? (ackJson['data']! as Map).cast<String, Object?>()
          : const <String, Object?>{};
      return BattleCommandRejected(
        ackJson['code'] as String? ?? 'UNKNOWN',
        data: data,
      );
    }
    return BattleCommandAccepted(ackJson);
  }

  @override
  void dispose() {
    _socket.dispose();
    unawaited(_events.close());
    unawaited(_statuses.close());
  }

  @visibleForTesting
  void handleServerEvent(String eventName, Object? payload) {
    // A late socket callback after dispose must not throw on the closed stream.
    if (_events.isClosed) return;
    try {
      _events.add(parseBattleServerEvent(eventName, payload));
    } on FormatException catch (error) {
      // A contract break must not end the battle: skip the event; a seq gap then resyncs.
      onUnreadableEvent(eventName, payload, error);
    }
  }

  void _handleConnectError(Object? error) {
    final isUnauthenticated =
        error is Map &&
        (error['message'] == 'UNAUTHENTICATED' ||
            (error['data'] is Map &&
                (error['data'] as Map)['code'] == 'UNAUTHENTICATED'));
    _changeStatus(
      isUnauthenticated
          ? BattleSocketStatus.refused
          : BattleSocketStatus.disconnected,
    );
  }

  void _changeStatus(BattleSocketStatus status) {
    if (_status == status || _statuses.isClosed) return;
    _status = status;
    _statuses.add(status);
  }
}
