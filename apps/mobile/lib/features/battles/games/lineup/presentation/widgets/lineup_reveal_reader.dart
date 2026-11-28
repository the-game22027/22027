import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';

/// Cached metadata from `round:start` + `lineup:wrong` events so `RoundEnded.reveal` has roles,
/// captaincy, title, shown names and wrong guesses.
class LineupRoundMemory {
  LineupRoundMemory({
    required this.title,
    required this.specs,
    required this.shownIds,
    List<String>? wrongEntries,
  }) : wrongEntries = wrongEntries ?? [];

  final String title;
  final List<LineupSlotSpec> specs;
  final Set<String> shownIds;
  final List<String> wrongEntries;
}

/// Parsed reveal of one finished `LINEUP` round (`08 §14.3`).
class LineupRevealedRound {
  const LineupRevealedRound({
    required this.roundNo,
    required this.questionId,
    required this.title,
    required this.slots,
    required this.fakeName,
    required this.fakeUnmaskedBy,
    required this.mePoints,
    required this.rivalPoints,
    required this.isComplete,
    required this.wrongEntries,
  });

  final int roundNo;
  final String questionId;
  final String title;
  final List<LineupRevealedSlot> slots;
  final String fakeName;
  final String? fakeUnmaskedBy;
  final int mePoints;
  final int rivalPoints;
  final bool isComplete;
  final List<String> wrongEntries;
}

class LineupRevealedSlot {
  const LineupRevealedSlot({
    required this.spec,
    required this.player,
    required this.owner,
    this.shirtNumber,
  });

  final LineupSlotSpec spec;
  final EntityRef player;
  final LineupSlotOwner owner;
  final int? shirtNumber;
}

const _defaultSpecs = [
  LineupSlotSpec(slot: 0, line: 'GK', role: 'GK', isCaptain: false),
  LineupSlotSpec(slot: 1, line: 'DEF', role: 'LB', isCaptain: false),
  LineupSlotSpec(slot: 2, line: 'DEF', role: 'CB', isCaptain: false),
  LineupSlotSpec(slot: 3, line: 'DEF', role: 'CB', isCaptain: false),
  LineupSlotSpec(slot: 4, line: 'DEF', role: 'RB', isCaptain: false),
  LineupSlotSpec(slot: 5, line: 'MID', role: 'CM', isCaptain: false),
  LineupSlotSpec(slot: 6, line: 'MID', role: 'DM', isCaptain: false),
  LineupSlotSpec(slot: 7, line: 'MID', role: 'CM', isCaptain: false),
  LineupSlotSpec(slot: 8, line: 'FWD', role: 'LW', isCaptain: false),
  LineupSlotSpec(slot: 9, line: 'FWD', role: 'CF', isCaptain: false),
  LineupSlotSpec(slot: 10, line: 'FWD', role: 'RW', isCaptain: false),
];

/// Parses a `RoundEnded` event into a [LineupRevealedRound] when its reveal has lineup `slots` and `fake`.
LineupRevealedRound? tryReadLineupReveal({
  required RoundEnded ended,
  required String youId,
  required String? rivalId,
  LineupRoundMemory? memory,
}) {
  if (!ended.reveal.containsKey('slots') || !ended.reveal.containsKey('fake')) {
    return null;
  }
  final reader = JsonObjectReader(ended.reveal, 'lineup reveal');
  final rawSlots = reader.readObjectList('slots');
  if (rawSlots.length != 11) return null;
  final fakeObj = reader.readObject('fake');
  final fakePlayer = readEntityRef(fakeObj.readObject('player'));
  final fakeUnmaskedBy = fakeObj.readOptionalString('unmaskedBy');
  final shownIds = memory?.shownIds ?? const <String>{};
  final parsedSlots = <LineupRevealedSlot>[];
  var allTaken = true;
  for (var i = 0; i < rawSlots.length; i++) {
    final slotObj = rawSlots[i];
    final slotIndex = slotObj.readInt('slot');
    final player = readEntityRef(slotObj.readObject('player'));
    final shirt = slotObj.readOptionalInt('shirtNumber');
    final placedBy = slotObj.readOptionalString('placedBy');
    final spec = memory != null && slotIndex < memory.specs.length
        ? memory.specs[slotIndex]
        : _defaultSpecs[i];
    final isShownStarter = shownIds.contains(player.entityId);
    final owner = switch (placedBy) {
      final id? when id == youId => LineupSlotOwner.me,
      final _? => LineupSlotOwner.rival,
      null when fakeUnmaskedBy != null && isShownStarter =>
        LineupSlotOwner.shown,
      null => LineupSlotOwner.none,
    };
    if (owner == LineupSlotOwner.none && !isShownStarter) {
      allTaken = false;
    }
    parsedSlots.add(
      LineupRevealedSlot(
        spec: spec,
        player: player,
        owner: owner,
        shirtNumber: shirt,
      ),
    );
  }
  return LineupRevealedRound(
    roundNo: ended.roundNo,
    questionId: ended.questionId,
    title: reader.readOptionalString('title') ?? memory?.title ?? '',
    slots: parsedSlots,
    fakeName: fakePlayer.name,
    fakeUnmaskedBy: fakeUnmaskedBy,
    mePoints: ended.pointsByParticipant[youId] ?? 0,
    rivalPoints: rivalId == null ? 0 : ended.pointsByParticipant[rivalId] ?? 0,
    isComplete: allTaken,
    wrongEntries: memory?.wrongEntries ?? const [],
  );
}
