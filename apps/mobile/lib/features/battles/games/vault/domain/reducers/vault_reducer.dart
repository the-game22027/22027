import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/vault/domain/events/vault_events.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';

/// The `VAULT` round after [event] (`08 §12`): pure, from server events only.
CurrentRound? applyVaultEvent(
  CurrentRound? round,
  VaultEvent event,
  RoundContext context,
) {
  switch (event) {
    case VaultRoundStarted():
      return VaultRound(
        roundNo: event.roundNo,
        questions: event.questions,
        slotCount: event.slotCount,
        roundDeadlineAt: event.roundDeadlineAt,
        nextLeakAt: event.firstLeakAt,
      );
    case VaultTried() when round is VaultRound:
      return round.copyWith(
        triesByParticipant: {
          ...round.triesByParticipant,
          event.participantId: event.tries,
        },
      );
    case VaultAnswerLeaked() when round is VaultRound:
      return round.copyWith(
        leakedAnswers: [
          ...round.leakedAnswers,
          VaultLeakedAnswer(position: event.position, answer: event.answer),
        ],
        nextLeakAt: () => event.nextLeakAt,
      );
    default:
      return round;
  }
}
