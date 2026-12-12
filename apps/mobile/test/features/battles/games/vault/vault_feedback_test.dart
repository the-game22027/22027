import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';
import 'package:the_game/features/battles/games/vault/presentation/view_models/vault_code_entry.dart';
import 'package:the_game/features/battles/games/vault/presentation/view_models/vault_feedback.dart';

VaultRound _round({
  int roundNo = 1,
  List<VaultLeakedAnswer> leaks = const [],
  Map<String, int> tries = const {},
  DateTime? lockedUntil,
}) => VaultRound(
  roundNo: roundNo,
  questions: const ['a', 'b', 'c', 'd'],
  slotCount: 4,
  roundDeadlineAt: DateTime.utc(2026, 11, 12, 10, 2),
  leakedAnswers: leaks,
  triesByParticipant: tries,
  yourLockedUntil: lockedUntil,
);

/// Games UX pass §12.1: which server changes play a haptic, and how typing fills the slots.
void main() {
  group('findVaultFeedback', () {
    test('a leak, my wrong code and the rival miss each count once', () {
      final before = _round();
      final after = _round(
        leaks: const [VaultLeakedAnswer(position: 2, answer: 7)],
        tries: const {'me': 1, 'rival': 2},
        lockedUntil: DateTime.utc(2026, 11, 12, 10, 0, 5),
      );
      expect(findVaultFeedback(before: before, after: after, me: 'me'), [
        VaultFeedback.leak,
        VaultFeedback.myWrongCode,
        VaultFeedback.rivalWrongTry,
      ]);
    });

    test('nothing across two rounds, or for a rebuild with the same state', () {
      final round = _round(tries: const {'rival': 1});
      expect(findVaultFeedback(before: round, after: round, me: 'me'), isEmpty);
      expect(
        findVaultFeedback(
          before: _round(),
          after: _round(roundNo: 2, tries: const {'rival': 1}),
          me: 'me',
        ),
        isEmpty,
      );
      expect(findVaultFeedback(before: null, after: round, me: 'me'), isEmpty);
    });

    test('my own try is not the rival missing', () {
      expect(
        findVaultFeedback(
          before: _round(),
          after: _round(tries: const {'me': 1}),
          me: 'me',
        ),
        isEmpty,
      );
    });
  });

  group('VaultCodeEntry', () {
    test('typing skips a leaked slot and a wrong code clears only mine', () {
      final entry = VaultCodeEntry()
        ..followRound(
          _round(leaks: const [VaultLeakedAnswer(position: 0, answer: 9)]),
        );
      expect(entry.slots, ['9', '', '', '']);
      expect(entry.activeSlot, 1);
      entry
        ..typeDigit('1', {0})
        ..typeDigit('2', {0})
        ..moveToNextSlot({0})
        ..typeDigit('3', {0});
      expect(entry.slots, ['9', '12', '3', '']);
      expect(entry.readCode(), isNull, reason: 'one slot is still empty');
      entry.clearTypedSlots({0});
      expect(entry.slots, ['9', '', '', '']);
      expect(entry.activeSlot, 1);
    });

    test('deleting goes back to the last slot with a digit', () {
      final entry = VaultCodeEntry()..followRound(_round());
      entry
        ..typeDigit('4', {})
        ..moveToNextSlot({})
        ..deleteLastDigit({});
      expect(entry.slots.first, '');
      expect(entry.activeSlot, 0);
    });
  });
}
