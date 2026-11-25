/// Plays one battle against the bot the way a screen would: it reacts to the battle state the
/// server builds and never knows an answer. The server judges every move, decides turns and
/// ends timers; this only sends what a player could send at that moment.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/application/battle_session_controller.dart';
import 'package:the_game/features/battles/application/battle_state.dart';
import 'package:the_game/features/battles/data/battle_events.dart';
import 'package:the_game/features/battles/data/battle_socket_connection.dart';
import 'package:the_game/features/battles/data/play_state_repository.dart';

import 'live_backend.dart';

/// A guess that is probably wrong, so wrong answers and misses are exercised too.
const _guess = 'Messi';

/// Names typed with no idea of the category: MINES burying (most are refused as
/// `NOT_IN_CATEGORY`, the server buries the rest at the deadline) and AUCTION proofs and steals.
const _nameGuesses = [
  'Messi',
  'Zidane',
  'Pele',
  'Maradona',
  'Ronaldo',
  'Henry',
];

/// HEX: one well-known name per English letter, so the typed text starts with the cell's letter
/// (the server refuses another first letter only for a right name).
const _famousNamesByLetter = {
  'A': 'Aguero',
  'B': 'Benzema',
  'C': 'Cafu',
  'D': 'Drogba',
  'E': 'Etoo',
  'F': 'Figo',
  'G': 'Gerrard',
  'H': 'Henry',
  'I': 'Iniesta',
  'J': 'Jorginho',
  'K': 'Kaka',
  'L': 'Lampard',
  'M': 'Messi',
  'N': 'Neymar',
  'O': 'Oblak',
  'P': 'Pirlo',
  'Q': 'Quaresma',
  'R': 'Ronaldo',
  'S': 'Salah',
  'T': 'Totti',
  'U': 'Umtiti',
  'V': 'Vieira',
  'W': 'Walcott',
  'X': 'Xavi',
  'Y': 'Yashin',
  'Z': 'Zidane',
};

/// How often the VAULT loop looks again while it waits for a leak or the end of a lockout.
const _vaultPollEvery = Duration(milliseconds: 300);

/// Rock, then paper, then scissors on replays, so a tie with the bot can happen.
const _rockPaperScissorsCycle = [
  RockPaperScissorsChoice.rock,
  RockPaperScissorsChoice.paper,
  RockPaperScissorsChoice.scissors,
];

class LiveBattleRun {
  LiveBattleRun(
    this.player,
    this.gameType, {
    this.dropSocketWhen,
    this.socketDownFor = const Duration(seconds: 1),
  });

  final LivePlayer player;
  final GameType gameType;

  /// The first time it holds, the socket drops for [socketDownFor] and connects again.
  final bool Function(BattleState battle)? dropSocketWhen;
  final Duration socketDownFor;

  /// Events, moves and phase changes in order; printed when the test fails.
  final log = <String>[];

  /// `seq` gaps seen before any socket drop. A normal run has none.
  final seqGaps = <String>[];
  final rockPaperScissorsResults = <RockPaperScissorsResult>[];

  /// MINES: your mines when the turns began (the server buried any missing ones), and the
  /// detector's private answer.
  int? minesAtFirstTurn;
  MineScanResult? scanResult;

  /// AUCTION: why each proof started, and how many names this device typed in a proof or a
  /// steal.
  final auctionProofReasons = <AuctionProofReason>[];
  int auctionProofAnswers = 0;
  int auctionStealAnswers = 0;

  /// VAULT: wrong tries this device made, the codes the server refused (`LOCKED_OUT` for the
  /// try sent on purpose while locked out), and the digits leaked to everyone.
  int vaultWrongTries = 0;
  final vaultRefusals = <String>[];
  int vaultLeaks = 0;

  /// HEX: the races this device saw, the ones started by its clear ("شيلها"), its wrong names
  /// (each locks it out of that race) and the answers the server refused.
  int hexRaces = 0;
  int hexClearedRaces = 0;
  int hexWrongAnswers = 0;
  final hexRefusals = <String>[];
  BattleCommandResult? hexClearResult;

  /// The `battle:resync` ack after the socket came back, and the state it left.
  BattleCommandResult? resyncAfterReconnect;
  BattleState? stateAfterReconnect;
  int connectCount = 0;

  final _finished = Completer<BattleSessionState>();
  final _pickedAttempts = <int>{};
  final _buzzedRounds = <int>{};
  final _playedGridTurns = <DateTime>{};
  final _playedMinesTurns = <int>{};
  final _pickedAuctionRounds = <int>{};
  final _playedAuctionTurns = <DateTime>{};
  final _raisedAuctionRounds = <int>{};
  final _sentAuctionAnswers = <String>{};
  bool _hasGoneAllIn = false;
  final _startedVaultRounds = <int>{};
  bool _hasTriedWhileLockedOut = false;
  final _playedHexPicks = <DateTime>{};
  final _answeredHexRaces = <DateTime>{};
  final _playedBridgeMoves = <DateTime>{};
  final _answeredThreadRooms = <(int, int)>{};
  bool _hasAnsweredHexWhileLockedOut = false;
  bool _hasStartedBurying = false;
  bool _isMoving = true;
  bool _hasDroppedSocket = false;
  bool _isSocketDropped = false;
  String? _battleId;
  String? _youParticipantId;
  int _lastSeenSeq = 0;

  BattleSessionController get controller =>
      player.read(battleSessionProvider.notifier);
  BattleSessionState get session => player.read(battleSessionProvider);
  bool get hasDroppedSocket => _hasDroppedSocket;

  /// Connects, joins matchmaking, waits for the bot and marks ready. Returns the new battle.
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

    controller.connect();
    await waitForBattleSession(
      player,
      (session) => session.connection == BattleSocketStatus.connected,
    );
    final join = await controller.joinMatchmaking(gameType);
    log.add('join: ${describeCommandResult(join)}');
    if (join is BattleCommandRejected) {
      fail('matchmaking:join was refused: ${join.code}');
    }
    final found = await waitForBattleSession(
      player,
      (session) => session.battle != null || session.lastServerError != null,
    );
    final error = found.lastServerError;
    if (error != null) fail('server error ${error.code}: ${error.message}');
    log.add('ready: ${describeCommandResult(await controller.markReady())}');
    return found.battle!;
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
        'rock-paper-scissors attempts ${rockPaperScissorsResults.length}, '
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
    unawaited(_makeMove(battle));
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
    if (battle != null && !battle.isFinished) await _makeMove(battle);
  }

  Future<void> _makeMove(BattleState battle) async {
    switch (battle.phase) {
      case BattlePhase.pickingFirst:
        await _pickRockPaperScissorsIfAsked(battle);
      case BattlePhase.inProgress:
        switch (battle.currentRound) {
          case final RevealRound round:
            await _buzzAndAnswerIfAllowed(battle, round);
          case final GridRound round:
            await _claimOrSkipIfYourTurn(battle, round);
          case final MinesRound round:
            await _buryOrAnswerMines(battle, round);
          case final AuctionRound round:
            await _playAuctionRound(battle, round);
          case final VaultRound round:
            if (_startedVaultRounds.add(round.roundNo)) {
              unawaited(_tryVaultAnswersUntilClosed(round.roundNo));
            }
          case final HexRound round:
            await _pickOrAnswerHex(battle, round);
          case final BridgeRound round:
            await _pickOrAnswerBridge(battle, round);
          case final ThreadRound round:
            await _answerThreadRoom(round);
          case LineupRound():
          case OneTwoRound():
          case ImposterRound():
          case null:
            break;
        }
      case BattlePhase.waitingReady:
      case BattlePhase.cancelled:
      case BattlePhase.completed:
      case BattlePhase.endedWhileAway:
        break;
    }
  }

  Future<void> _pickRockPaperScissorsIfAsked(BattleState battle) async {
    final duel = battle.firstMoverDuel;
    if (duel == null ||
        duel.pickDeadlineAt == null ||
        duel.hasPicked ||
        !_pickedAttempts.add(duel.attempt)) {
      return;
    }
    final choice =
        _rockPaperScissorsCycle[(duel.attempt - 1) %
            _rockPaperScissorsCycle.length];
    final pick = await controller.pickRockPaperScissors(choice);
    log.add(
      'rps pick ${choice.name} attempt ${duel.attempt}: '
      '${describeCommandResult(pick)}',
    );
  }

  Future<void> _buzzAndAnswerIfAllowed(
    BattleState battle,
    RevealRound round,
  ) async {
    if (round.revealedClues.length < 2 ||
        round.buzzHolderParticipantId != null ||
        round.lockedOutParticipantIds.contains(battle.youParticipantId) ||
        !_buzzedRounds.add(round.roundNo)) {
      return;
    }
    final buzz = await controller.buzz();
    log.add('buzz round ${round.roundNo}: ${describeCommandResult(buzz)}');
    if (buzz is! BattleCommandAccepted) return;
    final answer = (round.answerKind?.expectsNumber ?? false)
        ? await controller.answerWithNumber(0)
        : await controller.answerWithText(_guess);
    log.add('answer round ${round.roundNo}: ${describeCommandResult(answer)}');
  }

  /// Claims a free cell on every other turn and skips on the rest, so both commands run.
  Future<void> _claimOrSkipIfYourTurn(
    BattleState battle,
    GridRound round,
  ) async {
    final turnDeadlineAt = round.turnDeadlineAt;
    if (round.turnParticipantId != battle.youParticipantId ||
        turnDeadlineAt == null ||
        !_playedGridTurns.add(turnDeadlineAt)) {
      return;
    }
    final freeCell = _findFirstFreeCell(round);
    if (freeCell != null && _playedGridTurns.length.isOdd) {
      final claim = await controller.claimGridCell(freeCell, _guess);
      log.add(
        'claim (${freeCell.row},${freeCell.col}) round ${round.roundNo}: '
        '${describeCommandResult(claim)}',
      );
      if (claim is BattleCommandAccepted) return;
    }
    final skip = await controller.skipGridTurn();
    log.add('skip round ${round.roundNo}: ${describeCommandResult(skip)}');
  }

  Future<void> _buryOrAnswerMines(BattleState battle, MinesRound round) async {
    switch (round.phase) {
      case MinesPhase.burying:
        if (_hasStartedBurying) return;
        _hasStartedBurying = true;
        await _buryMinesFromGuesses(battle);
      case MinesPhase.turns:
        minesAtFirstTurn ??= round.yourMines.length;
        if (round.turnParticipantId != battle.youParticipantId ||
            !_playedMinesTurns.add(round.turnNo)) {
          return;
        }
        if (scanResult == null && (round.detectorUsesLeft ?? 1) > 0) {
          await _scanOnce(round);
        }
        final answer = await controller.answerMines(_guess);
        log.add(
          'mines answer turn ${round.turnNo}: ${describeCommandResult(answer)}',
        );
      case MinesPhase.closed:
        break;
    }
  }

  /// Stops at the config's number of mines, or when the server refuses another try.
  Future<void> _buryMinesFromGuesses(BattleState battle) async {
    final burying = battle.publicConfig['burying']! as Map<String, Object?>;
    final minesPerPlayer = burying['minesPerPlayer']! as int;
    for (final guess in _nameGuesses) {
      final round = session.battle?.currentRound;
      if (round is! MinesRound ||
          round.phase != MinesPhase.burying ||
          round.yourMines.length >= minesPerPlayer) {
        return;
      }
      final bury = await controller.buryMine(guess);
      log.add('bury $guess: ${describeCommandResult(bury)}');
      if (bury case BattleCommandRejected(
        code: 'NO_TRIES_LEFT' || 'ALL_MINES_BURIED' || 'BURY_WINDOW_CLOSED',
      )) {
        return;
      }
    }
  }

  /// Picks list 0, 1 or 2 in turn. The first opening bid of the battle is the all-in, later
  /// ones the config's minimum; a bid already on the table is raised once per round, then
  /// called. Proofs and steals type guesses until the server closes the phase.
  Future<void> _playAuctionRound(BattleState battle, AuctionRound round) async {
    final you = battle.youParticipantId;
    switch (round.phase) {
      case AuctionPhase.picking:
        if (round.pickerParticipantId != you ||
            !_pickedAuctionRounds.add(round.roundNo)) {
          return;
        }
        final list = (round.roundNo - 1) % round.lists.length;
        final pick = await controller.pickAuctionList(list);
        log.add(
          'auction pick $list round ${round.roundNo}: '
          '${describeCommandResult(pick)}',
        );
      case AuctionPhase.bidding:
        final deadline = round.deadline;
        if (round.turnParticipantId != you ||
            deadline == null ||
            !_playedAuctionTurns.add(deadline)) {
          return;
        }
        await _bidOrCallInAuction(battle, round);
      case AuctionPhase.proving:
        if (round.proverParticipantId != you) return;
        if (await _sendAuctionGuess(round, 'proof')) auctionProofAnswers++;
      case AuctionPhase.stealing:
        if (round.stealerParticipantId != you) return;
        if (await _sendAuctionGuess(round, 'steal')) auctionStealAnswers++;
      case AuctionPhase.closed:
        break;
    }
  }

  Future<void> _bidOrCallInAuction(
    BattleState battle,
    AuctionRound round,
  ) async {
    final answerCount = round.lists[round.pickedList!].answerCount;
    final currentBid = round.currentBid;
    final BattleCommandResult result;
    final String move;
    if (currentBid == null) {
      final bidding = battle.publicConfig['bidding']! as Map<String, Object?>;
      final amount = _hasGoneAllIn
          ? bidding['minOpeningBid']! as int
          : answerCount;
      _hasGoneAllIn = true;
      move = 'open $amount of $answerCount';
      result = await controller.bidInAuction(amount);
    } else if (currentBid + 1 < answerCount &&
        _raisedAuctionRounds.add(round.roundNo)) {
      move = 'raise to ${currentBid + 1}';
      result = await controller.bidInAuction(currentBid + 1);
    } else {
      move = 'call $currentBid';
      result = await controller.callAuctionBid();
    }
    log.add(
      'auction $move round ${round.roundNo}: ${describeCommandResult(result)}',
    );
  }

  /// One guess per verdict: the key changes only when `auction:answered` moved the round on.
  Future<bool> _sendAuctionGuess(AuctionRound round, String phase) async {
    final verdicts = round.saidNames.length + round.strikes;
    if (!_sentAuctionAnswers.add('${round.roundNo}-$phase-$verdicts')) {
      return false;
    }
    final guess = verdicts < _nameGuesses.length
        ? _nameGuesses[verdicts]
        : 'Not A Footballer $verdicts';
    final answer = await controller.answerInAuction(guess);
    log.add(
      'auction $phase $guess round ${round.roundNo}: '
      '${describeCommandResult(answer)}',
    );
    return answer is BattleCommandAccepted;
  }

  /// Picks the first open cell, or once per battle clears an opponent's cell. In each race it
  /// types one famous name with the cell's letter and, once per battle, a second one at once,
  /// which the server refuses `LOCKED_OUT` when the first was wrong.
  Future<void> _pickOrAnswerHex(BattleState battle, HexRound round) async {
    final you = battle.youParticipantId;
    switch (round.phase) {
      case HexPhase.picking:
        if (round.turnParticipantId != you ||
            !_playedHexPicks.add(round.deadline)) {
          return;
        }
        final opponentCell = round.owners.indexWhere(
          (owner) => owner != null && owner != you,
        );
        final canClear = (round.clearsLeft[you] ?? 0) > 0;
        if (hexClearResult == null && canClear && opponentCell >= 0) {
          final clear = await controller.pickHexCell(opponentCell, clear: true);
          hexClearResult = clear;
          log.add(
            'hex clear $opponentCell round ${round.roundNo}: '
            '${describeCommandResult(clear)}',
          );
          if (clear is BattleCommandAccepted) return;
        }
        final openCell = round.owners.indexOf(null);
        if (openCell < 0) return;
        final pick = await controller.pickHexCell(openCell);
        log.add(
          'hex pick $openCell round ${round.roundNo}: '
          '${describeCommandResult(pick)}',
        );
      case HexPhase.racing:
        final letter = round.letter;
        if (letter == null || !_answeredHexRaces.add(round.deadline)) return;
        final guess =
            _famousNamesByLetter[letter.toUpperCase()] ?? '${letter}zzz';
        await _answerHex(round, guess);
        if (_hasAnsweredHexWhileLockedOut) return;
        _hasAnsweredHexWhileLockedOut = true;
        await _answerHex(round, guess);
      case HexPhase.closed:
        break;
    }
  }

  /// THREAD: one probably wrong guess per room (a lockout), then nothing until the round ends.
  Future<void> _answerThreadRoom(ThreadRound round) async {
    final room = round.yourRoom;
    if (room == null || !_answeredThreadRooms.add((round.roundNo, room.room))) {
      return;
    }
    final answer = await controller.answerInThread(room.room, _guess);
    log.add(
      'thread answer $_guess room ${room.room} round ${round.roundNo}: '
      '${describeCommandResult(answer)}',
    );
  }

  /// BRIDGE: the first open line on my turn, then a guess that is probably wrong (a grey line).
  Future<void> _pickOrAnswerBridge(
    BattleState battle,
    BridgeRound round,
  ) async {
    final deadline = round.deadline;
    if (round.turnId != battle.youParticipantId ||
        deadline == null ||
        !_playedBridgeMoves.add(deadline)) {
      return;
    }
    switch (round.phase) {
      case BridgePhase.picking:
        final open = round.lines.firstWhere(
          (line) => !round.drawn.containsKey(line.line),
          orElse: () => const BridgeLine(line: -1, from: 0, to: 0),
        );
        if (open.line < 0) return;
        final pick = await controller.pickBridgeLine(open.line);
        log.add(
          'bridge pick ${open.line} round ${round.roundNo}: '
          '${describeCommandResult(pick)}',
        );
      case BridgePhase.answering:
        final answer = await controller.answerOnBridge(_guess);
        log.add(
          'bridge answer $_guess line ${round.line}: '
          '${describeCommandResult(answer)}',
        );
      case BridgePhase.closed:
        break;
    }
  }

  Future<void> _answerHex(HexRound round, String guess) async {
    final answer = await controller.answerInHex(guess);
    log.add(
      'hex answer $guess cell ${round.racingCell}: '
      '${describeCommandResult(answer)}',
    );
    if (answer case BattleCommandRejected(:final code)) hexRefusals.add(code);
  }

  /// VAULT has no turns, so this loop runs for the whole round: one blind try at once, one try
  /// while locked out (once per battle), then, like the bot, only when at most one slot is
  /// still unknown, guessing that slot from 0 up to [_vaultMaxGuess] (goals and most shirt
  /// numbers are small) and waiting out each lockout. A larger answer is left to the leaks or to
  /// a vault nobody opens, as for a player who does not know it.
  static const _vaultMaxGuess = 30;

  Future<void> _tryVaultAnswersUntilClosed(int roundNo) async {
    final triedValues = <int>{};
    var hasTriedBlind = false;
    while (_isMoving) {
      final battle = session.battle;
      final round = battle?.currentRound;
      if (battle == null ||
          battle.isFinished ||
          round is! VaultRound ||
          round.roundNo != roundNo) {
        return;
      }
      if (_isSocketDropped ||
          session.connection != BattleSocketStatus.connected) {
        await Future<void>.delayed(_vaultPollEvery);
        continue;
      }
      final known = {
        for (final leak in round.leakedAnswers) leak.position: leak.answer,
      };
      final unknown = [
        for (var position = 0; position < round.slotCount; position++)
          if (!known.containsKey(position)) position,
      ];
      final isLockedOut =
          session.clock.measureTimeLeftUntil(
            round.yourLockedUntil ?? DateTime.utc(2000),
            deviceNow: DateTime.now(),
          ) >
          Duration.zero;
      final shouldTryWhileLockedOut = isLockedOut && !_hasTriedWhileLockedOut;
      final untried = [
        for (var value = 0; value <= _vaultMaxGuess; value++)
          if (!triedValues.contains(value)) value,
      ];
      final canGuessLastSlot =
          !isLockedOut && unknown.length <= 1 && untried.isNotEmpty;
      if (hasTriedBlind && !shouldTryWhileLockedOut && !canGuessLastSlot) {
        await Future<void>.delayed(_vaultPollEvery);
        continue;
      }
      if (shouldTryWhileLockedOut) _hasTriedWhileLockedOut = true;
      final guess = unknown.isEmpty || !hasTriedBlind ? 0 : untried.first;
      if (hasTriedBlind && !shouldTryWhileLockedOut) triedValues.add(guess);
      hasTriedBlind = true;
      final answers = [
        for (var position = 0; position < round.slotCount; position++)
          known[position] ?? guess,
      ];
      final result = await controller.tryVaultAnswers(answers);
      log.add(
        'vault try ${answers.join('-')} round $roundNo: ${describeCommandResult(result)}',
      );
      switch (result) {
        case BattleCommandAccepted(:final ack):
          if (ack['data'] case {'opened': false}) vaultWrongTries++;
        case BattleCommandRejected(:final code):
          vaultRefusals.add(code);
      }
    }
  }

  /// Uses the detector, then waits for its private answer to reach the state.
  Future<void> _scanOnce(MinesRound round) async {
    final scan = await controller.scanForMine(_guess);
    log.add('mines scan turn ${round.turnNo}: ${describeCommandResult(scan)}');
    if (scan is! BattleCommandAccepted) return;
    final scanned = await waitForBattleSession(player, (session) {
      final current = session.battle?.currentRound;
      return current is! MinesRound || current.lastScanResult != null;
    }, timeout: const Duration(seconds: 5));
    final current = scanned.battle?.currentRound;
    if (current is MinesRound) scanResult = current.lastScanResult;
    log.add('mines scan result: ${scanResult?.name}');
  }

  void _recordEvent(BattleServerEvent event) {
    log.add(describeBattleEvent(event));
    if (event is BattleFound) {
      _battleId = event.battleId;
      _youParticipantId = event.youParticipantId;
      _lastSeenSeq = event.seq!;
      return;
    }
    if (event is RockPaperScissorsResult) rockPaperScissorsResults.add(event);
    if (event is AuctionProofStarted) auctionProofReasons.add(event.reason);
    if (event is VaultAnswerLeaked) vaultLeaks++;
    if (event is HexRaceStarted) {
      hexRaces++;
      if (event.wasCleared) hexClearedRaces++;
    }
    if (event is HexWrongAnswer && event.participantId == _youParticipantId) {
      hexWrongAnswers++;
    }
    final seq = event.seq;
    if (seq == null || event.battleId != _battleId) return;
    if (seq > _lastSeenSeq + 1 && !_hasDroppedSocket) {
      seqGaps.add(
        'seq $_lastSeenSeq was followed by $seq (${event.runtimeType})',
      );
    }
    if (seq > _lastSeenSeq) _lastSeenSeq = seq;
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

/// Waits until the player's battle session satisfies [isReached].
Future<BattleSessionState> waitForBattleSession(
  LivePlayer player,
  bool Function(BattleSessionState session) isReached, {
  Duration timeout = const Duration(seconds: 30),
}) {
  final current = player.read(battleSessionProvider);
  if (isReached(current)) return Future.value(current);
  final reached = Completer<BattleSessionState>();
  final subscription = player.container.listen(battleSessionProvider, (
    _,
    session,
  ) {
    if (isReached(session) && !reached.isCompleted) reached.complete(session);
  });
  return reached.future
      .timeout(
        timeout,
        onTimeout: () => fail(
          'the battle session did not reach the expected state in '
          '${timeout.inSeconds} s',
        ),
      )
      .whenComplete(subscription.close);
}

/// A finished battle leaves no queue ticket and no battle on the server. The battle row is
/// closed right after `battle:completed`, so this polls for a few seconds.
Future<void> expectPlayerToBeIdle(LivePlayer player) async {
  final repository = player.read(playStateRepositoryProvider);
  late PlayState playState;
  for (var attempt = 0; attempt < 10; attempt++) {
    playState = await repository.fetchPlayState();
    if (playState.isIdle) return;
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  fail(
    'play-state is not idle: battle ${playState.battleId} '
    '(${playState.battleStatus}), ticket ${playState.queuedTicket?.ticketId}',
  );
}

/// Checks shared by every run that should end normally.
void expectBattleCompletedWithPlacements(
  LiveBattleRun run,
  BattleSessionState result,
) {
  final error = result.lastServerError;
  expect(
    error,
    isNull,
    reason: 'server error ${error?.code}: ${error?.message}',
  );
  expect(
    run.player.unreadableEvents,
    isEmpty,
    reason: 'events the app could not read',
  );
  final battle = result.battle!;
  expect(battle.gameType, run.gameType);
  expect(battle.phase, BattlePhase.completed);
  expect(battle.needsResync, isFalse);
  expect(battle.completion!.endReason, 'COMPLETED');
  expect(battle.completion!.placements, hasLength(battle.players.length));
  expect(battle.completion!.yourPoints, isNotNull);
  for (final round in battle.finishedRounds) {
    expect(round.questionId, isNotEmpty, reason: 'round ${round.roundNo}');
  }
  if (!run.hasDroppedSocket) {
    expect(run.seqGaps, isEmpty, reason: 'seq gaps in a normal run');
    final roundCount = battle.publicConfig['roundCount']! as int;
    final targetScore = battle.publicConfig['targetScore'] as int?;
    if (targetScore == null) {
      expect(
        battle.finishedRounds,
        hasLength(roundCount),
        reason: 'every round of the config was played',
      );
    } else {
      // First to targetScore (AUCTION): it ends there or after the last round.
      final bestScore = battle.scores.values.fold(0, max);
      expect(
        battle.finishedRounds.length == roundCount || bestScore >= targetScore,
        isTrue,
        reason:
            '${battle.finishedRounds.length} of $roundCount rounds, '
            'best score $bestScore of $targetScore',
      );
    }
  }
}

GridCell? _findFirstFreeCell(GridRound round) {
  for (var row = 0; row < round.rows.length; row++) {
    for (var col = 0; col < round.cols.length; col++) {
      final cell = GridCell(row: row, col: col);
      if (!round.cellOwners.containsKey(cell)) return cell;
    }
  }
  return null;
}

String describeCommandResult(BattleCommandResult result) => switch (result) {
  BattleCommandAccepted() => 'accepted',
  BattleCommandRejected(:final code) => 'rejected $code',
};

String describeBattleEvent(BattleServerEvent event) {
  final details = switch (event) {
    BattleServerError(:final code) => code,
    RockPaperScissorsStarted(:final attempt) => 'attempt $attempt',
    RockPaperScissorsResult(:final attempt, :final picks, :final winnerId) =>
      'attempt $attempt ${picks.map((pick) => '${pick.choice.name}${pick.wasPickedByServer ? ' (auto)' : ''}').join(' vs ')}'
          '${winnerId == null ? ', tie' : ''}',
    RevealRoundStarted(:final roundNo, :final answerKind) =>
      'round $roundNo ${answerKind.code}',
    GridRoundStarted(:final roundNo) => 'round $roundNo',
    MinesTurnStarted(:final participantId, :final turnNo) =>
      'turn $turnNo $participantId',
    MinesAnswered(:final outcome) => outcome.name,
    AuctionRoundStarted(:final roundNo, :final pickerParticipantId) =>
      'round $roundNo picker $pickerParticipantId',
    AuctionListPicked(
      :final list,
      :final answerCount,
      :final wasPickedByServer,
    ) =>
      'list $list of $answerCount names${wasPickedByServer ? ' (auto)' : ''}',
    AuctionTurnStarted(:final participantId, :final currentBid) =>
      '$participantId on ${currentBid ?? 'no bid'}',
    AuctionBidPlaced(:final participantId, :final amount, :final isAllIn) =>
      '$participantId $amount${isAllIn ? ' all-in' : ''}',
    AuctionProofStarted(
      :final proverParticipantId,
      :final amount,
      :final reason,
    ) =>
      '$proverParticipantId proves $amount (${reason.name})',
    AuctionAnswered(
      :final phase,
      :final outcome,
      :final found,
      :final strikes,
    ) =>
      '${phase.name} ${outcome.name}, found $found, strikes $strikes',
    AuctionStealStarted(:final stealerParticipantId) => stealerParticipantId,
    HexRoundStarted(
      :final roundNo,
      :final size,
      :final firstPickerParticipantId,
    ) =>
      'round $roundNo, ${size}x$size, first pick $firstPickerParticipantId',
    HexTurnStarted(:final participantId) => participantId,
    HexRaceStarted(
      :final cell,
      :final letter,
      :final wasCleared,
      :final wasPickedByServer,
    ) =>
      'cell $cell letter $letter${wasCleared ? ' (cleared)' : ''}${wasPickedByServer ? ' (auto)' : ''}',
    HexWrongAnswer(:final participantId) => participantId,
    HexCellClaimed(:final cell, :final participantId, :final player) =>
      'cell $cell $participantId ${player.name}',
    HexRaceExpired(:final cell) => 'cell $cell',
    VaultRoundStarted(:final roundNo, :final slotCount) =>
      'round $roundNo, $slotCount slots',
    VaultTried(:final participantId, :final tries) =>
      '$participantId tries $tries',
    VaultAnswerLeaked(:final position, :final answer) =>
      'position $position is $answer',
    GridCellClaimed(:final cell, :final player) =>
      '(${cell.row},${cell.col}) ${player.name}',
    GridTurnMissed(:final hasTimedOut, :final wasSkipped) =>
      hasTimedOut ? 'timeout' : (wasSkipped ? 'skipped' : 'wrong'),
    WrongAnswerGiven(:final hasTimedOut) => hasTimedOut ? 'timeout' : 'wrong',
    BattleCompleted(:final endReason) => endReason,
    _ => '',
  };
  return '${event.seq ?? '-'} ${event.runtimeType} $details';
}
