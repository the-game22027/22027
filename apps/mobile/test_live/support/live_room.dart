/// A private room played by several test accounts at once, one device each (rooms have no bots,
/// `03` §3.5): the host makes it, the others join with its code, the host starts it, and
/// everybody marks ready. Every player records their own events, so a failed run prints what
/// each of them saw.
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import '../live_backend.dart';
import 'battle_session_waits.dart';
import 'describe_battle.dart';
import 'game_types.dart';
import 'seq_gap_watch.dart';

/// One account in the room, with what it saw.
class LiveRoomSeat {
  LiveRoomSeat(this.player, this.label);

  final LivePlayer player;
  final String label;
  final log = <String>[];
  final seqGapWatch = SeqGapWatch();

  /// True after this seat dropped its socket on purpose: gaps are then expected.
  bool hasDroppedSocket = false;

  BattleSessionViewModel get controller =>
      player.read(battleSessionProvider.notifier);
  BattleSessionState get session => player.read(battleSessionProvider);
  BattleState get battle => session.battle!;
  String get participantId => battle.youParticipantId;

  /// This seat's round now, as the reducer built it from the server's events.
  T roundAs<T extends CurrentRound>() => battle.currentRound! as T;

  /// Waits until this seat's session satisfies [isReached].
  Future<BattleSessionState> waitFor(
    bool Function(BattleSessionState session) isReached, {
    Duration timeout = const Duration(seconds: 30),
  }) => waitForBattleSession(player, isReached, timeout: timeout);
}

/// Signs in [count] fresh accounts, connects them, and has the first one host a room for
/// [gameType] with [roundCount] rounds. Returns the seats once everyone is in the battle and
/// ready: the host first.
Future<List<LiveRoomSeat>> startLiveRoomBattle({
  required GameType gameType,
  required int roundCount,
  int count = 3,
}) async {
  final seats = <LiveRoomSeat>[];
  for (var index = 0; index < count; index++) {
    final label = 'seat${index + 1}';
    final seat = LiveRoomSeat(
      await signInFreshLivePlayer('room-$label'),
      label,
    );
    seats.add(seat);
    addTearDown(() => printOnFailure('--- $label ---\n${seat.log.join('\n')}'));
    final events = seat.player
        .read(battleSocketConnectionProvider)
        .events
        .listen((event) {
          seat.log.add(describeBattleEvent(event));
          seat.seqGapWatch.record(
            event,
            hasDroppedSocket: seat.hasDroppedSocket,
          );
        });
    addTearDown(events.cancel);
    seat.controller.connect();
    await seat.waitFor((s) => s.connection == BattleSocketStatus.connected);
  }
  final host = seats.first;
  addTearDown(() => _forfeitAndCloseRoom(seats));

  final room = await host.controller.createRoom(gameType);
  await host.controller.updateRoom(
    segments: [RoomSegmentChoice(gameType: gameType, roundCount: roundCount)],
  );
  host.log.add('room ${room.code} created');
  for (final guest in seats.skip(1)) {
    await guest.controller.joinRoom(room.code);
    guest.log.add('joined room ${room.code}');
  }
  await host.waitFor((s) => (s.room?.members.length ?? 0) == count);

  final battleId = await host.controller.startRoomBattle();
  host.log.add('battle $battleId started');
  for (final seat in seats) {
    await seat.waitFor((s) => s.battle != null || s.lastServerError != null);
    final error = seat.session.lastServerError;
    if (error != null) fail('${seat.label}: server error ${error.code}');
    seat.log.add(
      'ready: ${describeCommandResult(await seat.controller.markReady())}',
    );
  }
  return seats;
}

Future<void> _forfeitAndCloseRoom(List<LiveRoomSeat> seats) async {
  for (final seat in seats) {
    final battle = seat.session.battle;
    if (battle != null &&
        !battle.isFinished &&
        seat.session.connection == BattleSocketStatus.connected) {
      await seat.controller.forfeitBattle();
    }
  }
  try {
    await seats.first.controller.closeRoom();
  } on Object {
    // The room may already be gone once its battle ended; a leftover room is harmless.
  }
}
