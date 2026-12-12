import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';

/// What I am typing into the vault: one string per slot and the slot I type in. Leaked slots
/// hold their answer and are skipped. Plain Dart: the screen calls it inside `setState`.
class VaultCodeEntry {
  int? _roundNo;
  List<String> slots = const [];
  int activeSlot = 0;

  /// Follows [round]: a new round starts empty (or from [seed], for golden tests), and a leak
  /// fills its slot.
  void followRound(VaultRound round, {List<String>? seed}) {
    final leaked = {for (final l in round.leakedAnswers) l.position: l.answer};
    if (_roundNo != round.roundNo || slots.length != round.slotCount) {
      _roundNo = round.roundNo;
      slots = List<String>.generate(round.slotCount, (i) {
        if (leaked.containsKey(i)) return '${leaked[i]}';
        return seed != null && i < seed.length ? seed[i] : '';
      });
      activeSlot = _findFirstEditableSlot(leaked.keys.toSet());
      return;
    }
    for (final leak in leaked.entries) {
      if (leak.key < slots.length) slots[leak.key] = '${leak.value}';
    }
    if (leaked.containsKey(activeSlot)) {
      activeSlot = _findFirstEditableSlot(leaked.keys.toSet());
    }
  }

  /// Adds [digit] to the slot I type in; an answer has at most 4 digits.
  void typeDigit(String digit, Set<int> leaked) {
    if (slots.isEmpty || leaked.contains(activeSlot)) return;
    if (slots[activeSlot].length >= 4) return;
    slots[activeSlot] = '${slots[activeSlot]}$digit';
  }

  /// Deletes the last digit, going back to an earlier slot when this one is empty.
  void deleteLastDigit(Set<int> leaked) {
    for (var i = activeSlot; i >= 0 && slots.isNotEmpty; i--) {
      if (!leaked.contains(i) && slots[i].isNotEmpty) {
        activeSlot = i;
        slots[i] = slots[i].substring(0, slots[i].length - 1);
        return;
      }
    }
  }

  void moveToNextSlot(Set<int> leaked) {
    for (var offset = 1; offset <= slots.length; offset++) {
      final candidate = (activeSlot + offset) % slots.length;
      if (!leaked.contains(candidate)) {
        activeSlot = candidate;
        return;
      }
    }
  }

  /// After a wrong code: the slots I typed are cleared, the leaked ones stay.
  void clearTypedSlots(Set<int> leaked) {
    for (var i = 0; i < slots.length; i++) {
      if (!leaked.contains(i)) slots[i] = '';
    }
    activeSlot = _findFirstEditableSlot(leaked);
  }

  /// Every slot as a number, or null while one is empty.
  List<int>? readCode() {
    final numbers = [for (final slot in slots) int.tryParse(slot)];
    return numbers.any((number) => number == null) ? null : numbers.cast<int>();
  }

  int _findFirstEditableSlot(Set<int> leaked) {
    for (var i = 0; i < slots.length; i++) {
      if (!leaked.contains(i) && slots[i].isEmpty) return i;
    }
    for (var i = 0; i < slots.length; i++) {
      if (!leaked.contains(i)) return i;
    }
    return 0;
  }
}
