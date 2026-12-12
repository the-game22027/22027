import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';

/// A change of a Vault round that plays a haptic (games UX pass §12.1). Read from the server's
/// events only: a leak, my wrong code (its ack's `lockedUntil`), the rival's wrong try.
enum VaultFeedback { leak, myWrongCode, rivalWrongTry }

/// The haptic moments between [before] and [after] of the same round, for [me]; none across two
/// rounds, or before the first.
List<VaultFeedback> findVaultFeedback({
  required VaultRound? before,
  required VaultRound after,
  required String me,
}) {
  if (before == null || before.roundNo != after.roundNo) return const [];
  return [
    if (after.leakedAnswers.length > before.leakedAnswers.length)
      VaultFeedback.leak,
    if (after.yourLockedUntil != null &&
        after.yourLockedUntil != before.yourLockedUntil)
      VaultFeedback.myWrongCode,
    if (_rivalTriesOf(after, me) > _rivalTriesOf(before, me))
      VaultFeedback.rivalWrongTry,
  ];
}

int _rivalTriesOf(VaultRound round, String me) => round
    .triesByParticipant
    .entries
    .where((entry) => entry.key != me)
    .fold(0, (sum, entry) => sum + entry.value);
