import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// HIGH_PRESS: stacks the first dealt card until the stack has [_challengeFromDepth] cards, then
/// claims once per battle when the server allows it, otherwise challenges («أثبت!»). It stacks
/// whenever neither is allowed. As prover it types one probably wrong name.
class HighPressMoves extends LiveGameMoves {
  HighPressMoves(super.context);

  /// Every proof this device saw start, and the ack results of its own proofs
  /// (`RIGHT`, `WRONG` or `BURNED`).
  final proofKinds = <PressProofKind>[];
  final proofResults = <String>[];
  int stackedCards = 0;

  static const _challengeFromDepth = 3;

  final _playedTurns = <DateTime>{};
  final _provedRounds = <int>{};
  bool _hasClaimed = false;

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! HighPressRound) return;
    switch (round.phase) {
      case HighPressPhase.turn:
        final deadline = round.turnDeadlineAt;
        if (round.turnParticipantId != battle.youParticipantId ||
            deadline == null ||
            !_playedTurns.add(deadline)) {
          return;
        }
        await _stackOrCall(round);
      case HighPressPhase.proving:
        if (round.proof?.proverId != battle.youParticipantId ||
            !_provedRounds.add(round.roundNo)) {
          return;
        }
        final prove = await controller.highPress.prove(liveGuess);
        context.log.add(
          'press prove $liveGuess round ${round.roundNo}: '
          '${describeCommandResult(prove)}',
        );
        if (prove case BattleCommandAccepted(:final ack)) {
          if (ack['data'] case {'result': final String result}) {
            proofResults.add(result);
          }
        }
      case HighPressPhase.closed:
        break;
    }
  }

  @override
  void record(BattleServerEvent event) {
    if (event is HighPressProofStarted) proofKinds.add(event.kind);
  }

  Future<void> _stackOrCall(HighPressRound round) async {
    final wantsToCall = round.depth >= _challengeFromDepth || !round.canStack;
    final BattleCommandResult result;
    final String move;
    if (wantsToCall && round.canClaim && !_hasClaimed) {
      _hasClaimed = true;
      move = 'claim';
      result = await controller.highPress.claim();
    } else if (wantsToCall && round.canChallenge) {
      move = 'challenge';
      result = await controller.highPress.challenge();
    } else if (round.canStack && round.yourCards.isNotEmpty) {
      final card = round.yourCards.first;
      move = 'stack ${card.cardId}';
      result = await controller.highPress.stack(card.cardId);
      if (result is BattleCommandAccepted) stackedCards++;
    } else {
      return;
    }
    context.log.add(
      'press $move depth ${round.depth} round ${round.roundNo}: '
      '${describeCommandResult(result)}',
    );
  }
}
