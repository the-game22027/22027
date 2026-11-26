/// One log line per command result and per event, for the output of a failed live test.
library;

import 'game_types.dart';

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
    HighPressRoundStarted(:final roundNo, :final base) =>
      'round $roundNo base ${base.cardId}',
    HighPressTurnStarted(:final participantId, :final depth, :final cards) =>
      '$participantId at depth $depth, ${cards.length} cards dealt',
    HighPressCardStacked(:final participantId, :final card, :final pot) =>
      '$participantId ${card.cardId}, pot $pot',
    HighPressProofStarted(:final kind, :final proverId) =>
      '${kind.name}: $proverId proves',
    BattleCompleted(:final endReason) => endReason,
    _ => '',
  };
  return '${event.seq ?? '-'} ${event.runtimeType} $details';
}
