import 'dart:async';

import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// How often the loop looks again while it waits for a leak or the end of a lockout.
const _pollEvery = Duration(milliseconds: 300);

/// The largest value guessed for the last unknown slot: goals and most shirt numbers are
/// small. A larger answer is left to the leaks or to a vault nobody opens, as for a player who
/// does not know it.
const _maxGuess = 30;

/// VAULT has no turns, so one loop runs for the whole round: one blind try at once, one try
/// while locked out (once per battle), then, like the bot, only when at most one slot is still
/// unknown, guessing that slot from 0 up to [_maxGuess] and waiting out each lockout.
class VaultMoves extends LiveGameMoves {
  VaultMoves(super.context);

  /// Wrong tries this device made, the codes the server refused (`LOCKED_OUT` for the try
  /// sent on purpose while locked out), and the digits leaked to everyone.
  int wrongTries = 0;
  final refusals = <String>[];
  int leaks = 0;

  final _startedRounds = <int>{};
  bool _hasTriedWhileLockedOut = false;

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is VaultRound && _startedRounds.add(round.roundNo)) {
      unawaited(_tryAnswersUntilClosed(round.roundNo));
    }
  }

  @override
  void record(BattleServerEvent event) {
    if (event is VaultAnswerLeaked) leaks++;
  }

  Future<void> _tryAnswersUntilClosed(int roundNo) async {
    final triedValues = <int>{};
    var hasTriedBlind = false;
    while (context.isMoving) {
      final session = context.session;
      final battle = session.battle;
      final round = battle?.currentRound;
      if (battle == null ||
          battle.isFinished ||
          round is! VaultRound ||
          round.roundNo != roundNo) {
        return;
      }
      if (!context.isSocketUp) {
        await Future<void>.delayed(_pollEvery);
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
        for (var value = 0; value <= _maxGuess; value++)
          if (!triedValues.contains(value)) value,
      ];
      final canGuessLastSlot =
          !isLockedOut && unknown.length <= 1 && untried.isNotEmpty;
      if (hasTriedBlind && !shouldTryWhileLockedOut && !canGuessLastSlot) {
        await Future<void>.delayed(_pollEvery);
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
      final result = await controller.vault.tryAnswers(answers);
      context.log.add(
        'vault try ${answers.join('-')} round $roundNo: ${describeCommandResult(result)}',
      );
      switch (result) {
        case BattleCommandAccepted(:final ack):
          if (ack['data'] case {'opened': false}) wrongTries++;
        case BattleCommandRejected(:final code):
          refusals.add(code);
      }
    }
  }
}
