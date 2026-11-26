import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// AUCTION: picks list 0, 1 or 2 in turn. The first opening bid of the battle is the all-in,
/// later ones the config's minimum; a bid already on the table is raised once per round, then
/// called. Proofs and steals type guesses until the server closes the phase.
class AuctionMoves extends LiveGameMoves {
  AuctionMoves(super.context);

  /// Why each proof started, and how many names this device typed in a proof or a steal.
  final proofReasons = <AuctionProofReason>[];
  int proofAnswers = 0;
  int stealAnswers = 0;

  final _pickedRounds = <int>{};
  final _playedTurns = <DateTime>{};
  final _raisedRounds = <int>{};
  final _sentAnswers = <String>{};
  bool _hasGoneAllIn = false;

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! AuctionRound) return;
    final you = battle.youParticipantId;
    switch (round.phase) {
      case AuctionPhase.picking:
        if (round.pickerParticipantId != you ||
            !_pickedRounds.add(round.roundNo)) {
          return;
        }
        final list = (round.roundNo - 1) % round.lists.length;
        final pick = await controller.auction.pickList(list);
        context.log.add(
          'auction pick $list round ${round.roundNo}: '
          '${describeCommandResult(pick)}',
        );
      case AuctionPhase.bidding:
        final deadline = round.deadline;
        if (round.turnParticipantId != you ||
            deadline == null ||
            !_playedTurns.add(deadline)) {
          return;
        }
        await _bidOrCall(battle, round);
      case AuctionPhase.proving:
        if (round.proverParticipantId != you) return;
        if (await _sendGuess(round, 'proof')) proofAnswers++;
      case AuctionPhase.stealing:
        if (round.stealerParticipantId != you) return;
        if (await _sendGuess(round, 'steal')) stealAnswers++;
      case AuctionPhase.closed:
        break;
    }
  }

  @override
  void record(BattleServerEvent event) {
    if (event is AuctionProofStarted) proofReasons.add(event.reason);
  }

  Future<void> _bidOrCall(BattleState battle, AuctionRound round) async {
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
      result = await controller.auction.bid(amount);
    } else if (currentBid + 1 < answerCount &&
        _raisedRounds.add(round.roundNo)) {
      move = 'raise to ${currentBid + 1}';
      result = await controller.auction.bid(currentBid + 1);
    } else {
      move = 'call $currentBid';
      result = await controller.auction.callBid();
    }
    context.log.add(
      'auction $move round ${round.roundNo}: ${describeCommandResult(result)}',
    );
  }

  /// One guess per verdict: the key changes only when `auction:answered` moved the round on.
  Future<bool> _sendGuess(AuctionRound round, String phase) async {
    final verdicts = round.saidNames.length + round.strikes;
    if (!_sentAnswers.add('${round.roundNo}-$phase-$verdicts')) return false;
    final guess = verdicts < liveNameGuesses.length
        ? liveNameGuesses[verdicts]
        : 'Not A Footballer $verdicts';
    final answer = await controller.auction.answer(guess);
    context.log.add(
      'auction $phase $guess round ${round.roundNo}: '
      '${describeCommandResult(answer)}',
    );
    return answer is BattleCommandAccepted;
  }
}
