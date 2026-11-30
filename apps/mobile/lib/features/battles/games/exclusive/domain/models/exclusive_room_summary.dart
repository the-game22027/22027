import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';

/// What the rounds played so far add up to, for the room's result screen (artboard
/// `ExclusiveEnd`). It only counts the rows the server revealed; it never scores anything.
class ExclusiveRoomSummary {
  const ExclusiveRoomSummary({
    required this.exclusivesByParticipant,
    required this.burnedByParticipant,
    required this.readHitsByParticipant,
    this.mostClashedName,
    this.mostClashedCount = 0,
  });

  /// How many exclusives each player scored.
  final Map<String, int> exclusivesByParticipant;

  /// How many of each player's exclusives a friend's read burned.
  final Map<String, int> burnedByParticipant;
  final Map<String, int> readHitsByParticipant;
  final String? mostClashedName;
  final int mostClashedCount;

  /// The player with the most right reads, or null when nobody read right.
  String? get bestReaderId {
    final best = readHitsByParticipant.entries.fold<MapEntry<String, int>?>(
      null,
      (top, entry) => top == null || entry.value > top.value ? entry : top,
    );
    return best?.key;
  }
}

ExclusiveRoomSummary summarizeExclusiveRounds(List<ExclusiveReveal> reveals) {
  final exclusives = <String, int>{};
  final burned = <String, int>{};
  final readHits = <String, int>{};
  final clashes = <String, int>{};
  for (final row in [for (final reveal in reveals) ...reveal.rows]) {
    final tally = switch (row.kind) {
      ExclusiveRowKind.exclusive => exclusives,
      ExclusiveRowKind.burned => burned,
      ExclusiveRowKind.readHit => readHits,
      _ => null,
    };
    if (tally != null) {
      for (final id in row.participantIds) {
        tally[id] = (tally[id] ?? 0) + 1;
      }
    }
    final name = row.entityName;
    if (row.kind == ExclusiveRowKind.clash && name != null) {
      clashes[name] = (clashes[name] ?? 0) + 1;
    }
  }
  final top = clashes.entries.fold<MapEntry<String, int>?>(
    null,
    (best, entry) => best == null || entry.value > best.value ? entry : best,
  );
  return ExclusiveRoomSummary(
    exclusivesByParticipant: exclusives,
    burnedByParticipant: burned,
    readHitsByParticipant: readHits,
    mostClashedName: top?.key,
    mostClashedCount: top?.value ?? 0,
  );
}
