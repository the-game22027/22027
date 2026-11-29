/// Plays one battle against the bot the way a screen would: it reacts to the battle state the
/// server builds and never knows an answer. The server judges every move, decides turns and
/// ends timers; this only sends what a player could send at that moment. Each game's moves live
/// in `moves/`, so this run knows no game.
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import 'live_backend.dart';
import 'moves/live_game_moves.dart';
import 'moves/live_moves.dart';
import 'support/battle_session_waits.dart';
import 'support/describe_battle.dart';
import 'support/game_types.dart';
import 'support/join_live_battle.dart';
import 'support/seq_gap_watch.dart';

class LiveBattleRun implements LiveMoveContext {
  LiveBattleRun(
    this.player,
    this.gameType, {
    this.dropSocketWhen,
    this.socketDownFor = const Duration(seconds: 1),
  });

  @override
  final LivePlayer player;
  final GameType gameType;

  /// The first time it holds, the socket drops for [socketDownFor] and connects again.
  final bool Function(BattleState battle)? dropSocketWhen;
  final Duration socketDownFor;

  @override
  final log = <String>[];

  late final moves = LiveMoves(this);

  /// The `battle:resync` ack after the socket came back, and the state it left.
  BattleCommandResult? resyncAfterReconnect;
  BattleState? stateAfterReconnect;
  int connectCount = 0;

  final _seqGapWatch = SeqGapWatch();
  final _finished = Completer<BattleSessionState>();
  bool _isMoving = true;
  bool _hasDroppedSocket = false;
  bool _isSocketDropped = false;

  @override
  BattleSessionViewModel get controller =>
      player.read(battleSessionProvider.notifier);
  @override
  BattleSessionState get session => player.read(battleSessionProvider);
  @override
  bool get isMoving => _isMoving;
  @override
  bool get isSocketUp =>
      !_isSocketDropped && session.connection == BattleSocketStatus.connected;
  bool get hasDroppedSocket => _hasDroppedSocket;

  /// `seq` gaps seen before any socket drop. A normal run has none.
  List<String> get seqGaps => _seqGapWatch.gaps;

  /// Starts recording and moving, then joins a battle against the bot. Returns the new battle.
  Future<BattleState> start() async {
    addTearDown(() => printOnFailure(log.join('\n')));
    addTearDown(_forfeitIfStillRunning);
    // Runs before the container is disposed: a VAULT loop waiting to look again stops here.
    addTearDown(stopMoving);
    final eventSubscription = player
        .read(battleSocketConnectionProvider)
        .events
        .listen(_recordEvent);
    addTearDown(eventSubscription.cancel);
    final sessionSubscription = player.container.listen(
      battleSessionProvider,
      _reactToSession,
    );
    addTearDown(sessionSubscription.close);

    return joinLiveBattleAndMarkReady(this, gameType);
  }

  Future<BattleSessionState> waitUntilFinished({
    Duration timeout = const Duration(minutes: 5),
  }) => _finished.future.timeout(
    timeout,
    onTimeout: () => fail(
      'no end after ${timeout.inMinutes} minutes; '
      'phase ${session.battle?.phase}',
    ),
  );

  /// From now on this device only watches, for example after another device took over.
  void stopMoving() => _isMoving = false;

  /// One line for the test output: how the battle went.
  String summarize(BattleSessionState result) {
    final battle = result.battle;
    return '${convertGameTypeToCode(gameType)}: '
        'end ${battle?.completion?.endReason}, '
        'you ${battle?.completion?.yourOutcome?.name}, '
        'rounds ${battle?.finishedRounds.length}, '
        'rock-paper-scissors attempts ${moves.firstMover.results.length}, '
        'clock offset ${result.clock.offset.inMilliseconds} ms, '
        'connects $connectCount';
  }

  void _reactToSession(BattleSessionState? previous, BattleSessionState next) {
    if (next.connection != previous?.connection) {
      log.add('socket ${next.connection.name}');
      if (next.connection == BattleSocketStatus.connected) connectCount++;
    }
    final battle = next.battle;
    if (battle?.phase != previous?.battle?.phase) {
      log.add('phase ${battle?.phase.name}');
    }
    if (next.lastServerError != null && !_finished.isCompleted) {
      _finished.complete(next);
    }
    if (battle == null) return;
    if (battle.isFinished && !_finished.isCompleted) _finished.complete(next);
    if (battle.needsResync &&
        !(previous?.battle?.needsResync ?? false) &&
        !_hasDroppedSocket) {
      seqGaps.add('the reducer asked for a resync after seq ${battle.lastSeq}');
    }
    if (!_isMoving ||
        _isSocketDropped ||
        next.connection != BattleSocketStatus.connected) {
      return;
    }

    final dropSocketWhen = this.dropSocketWhen;
    if (dropSocketWhen != null &&
        !_hasDroppedSocket &&
        !battle.isFinished &&
        dropSocketWhen(battle)) {
      _hasDroppedSocket = true;
      unawaited(_dropSocketAndReconnect());
      return;
    }
    unawaited(moves.play(battle));
  }

  Future<void> _dropSocketAndReconnect() async {
    _isSocketDropped = true;
    log.add('dropping the socket for ${socketDownFor.inMilliseconds} ms');
    controller.disconnect();
    await Future<void>.delayed(socketDownFor);
    controller.connect();
    await waitForBattleSession(
      player,
      (session) => session.connection == BattleSocketStatus.connected,
    );
    // The controller resyncs on connect by itself; this second one shows what it gets back.
    final resync = await controller.resynchronizeBattle();
    resyncAfterReconnect = resync;
    stateAfterReconnect = session.battle;
    log.add(
      'resync after reconnect: ${describeCommandResult(resync)}, '
      'phase ${stateAfterReconnect?.phase.name}, '
      'lastSeq ${stateAfterReconnect?.lastSeq}',
    );
    _isSocketDropped = false;
    final battle = session.battle;
    if (battle != null && !battle.isFinished) await moves.play(battle);
  }

  void _recordEvent(BattleServerEvent event) {
    log.add(describeBattleEvent(event));
    _seqGapWatch.record(event, hasDroppedSocket: _hasDroppedSocket);
    moves.record(event);
  }

  /// A failed test must not leave a running battle behind for the next run.
  Future<void> _forfeitIfStillRunning() async {
    final battle = session.battle;
    if (battle == null || battle.isFinished) return;
    if (session.connection != BattleSocketStatus.connected) return;
    log.add(
      'teardown forfeit: ${describeCommandResult(await controller.forfeitBattle())}',
    );
  }
}
