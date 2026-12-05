import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Friend IDs currently picked on the Squad bench for the next room (`SquadNext.dc.html`).
/// Shared within the social feature so accepting a request in Discover and tapping "العب معاه"
/// lands on Squad with that friend already picked on the bench.
class SquadBenchSelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String userId) {
    final next = {...state};
    if (!next.remove(userId)) next.add(userId);
    state = next;
  }

  void pick(String userId) {
    if (state.contains(userId)) return;
    state = {...state, userId};
  }

  void clear() {
    if (state.isEmpty) return;
    state = const {};
  }
}

final squadBenchSelectionProvider =
    NotifierProvider<SquadBenchSelectionNotifier, Set<String>>(
      SquadBenchSelectionNotifier.new,
    );
