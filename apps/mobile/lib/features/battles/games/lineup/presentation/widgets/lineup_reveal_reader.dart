import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_point_values.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_teams.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';

/// One wrong name typed during a round, kept for the reveal's "wrong guesses" line.
class LineupWrongEntry {
  const LineupWrongEntry({required this.playerName, required this.isMine});

  final String playerName;
  final bool isMine;
}

/// What only the live round knew and the reveal does not repeat: the shown names (to mark the real
/// ones placed for nobody) and the wrong names. After a reconnect it is empty and the reveal still works.
class LineupRoundMemory {
  LineupRoundMemory({required this.shownIds});

  final Set<String> shownIds;
  final List<LineupWrongEntry> wrongEntries = [];
}

/// Parsed reveal of one finished `LINEUP` round (`08 §14.3`).
class LineupRevealedRound {
  const LineupRevealedRound({
    required this.roundNo,
    required this.questionId,
    required this.title,
    required this.pointValues,
    required this.slots,
    required this.fakeName,
    required this.fakeUnmaskedBy,
    required this.mePoints,
    required this.rivalPoints,
    required this.isComplete,
    required this.wrongEntries,
    this.teams,
  });

  final int roundNo;
  final String questionId;
  final String title;
  final LineupTeams? teams;
  final LineupPointValues pointValues;
  final List<LineupRevealedSlot> slots;
  final String fakeName;
  final String? fakeUnmaskedBy;
  final int mePoints;
  final int rivalPoints;
  final bool isComplete;
  final List<LineupWrongEntry> wrongEntries;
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

/// Parses a `RoundEnded` event into a [LineupRevealedRound] when its reveal has lineup `slots` and `fake`.
/// Everything shown comes from the reveal itself; [memory] only adds the shown names and wrong guesses.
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
  final fakeObj = reader.readObject('fake');
  final fakePlayer = readEntityRef(fakeObj.readObject('player'));
  final fakeUnmaskedBy = fakeObj.readOptionalString('unmaskedBy');
  final shownIds = memory?.shownIds ?? const <String>{};
  final parsedSlots = <LineupRevealedSlot>[];
  var allTaken = true;
  for (final slotObj in reader.readObjectList('slots')) {
    final player = readEntityRef(slotObj.readObject('player'));
    final placedBy = slotObj.readOptionalString('placedBy');
    final isShownStarter = shownIds.contains(player.entityId);
    final owner = switch (placedBy) {
      final id? when id == youId => LineupSlotOwner.me,
      final _? => LineupSlotOwner.rival,
      null when fakeUnmaskedBy != null && isShownStarter =>
        LineupSlotOwner.shown,
      null => LineupSlotOwner.none,
    };
    if (owner == LineupSlotOwner.none && !isShownStarter) allTaken = false;
    parsedSlots.add(
      LineupRevealedSlot(
        spec: LineupSlotSpec.fromJson(slotObj),
        player: player,
        owner: owner,
        shirtNumber: slotObj.readOptionalInt('shirtNumber'),
      ),
    );
  }
  return LineupRevealedRound(
    roundNo: ended.roundNo,
    questionId: ended.questionId,
    title: reader.readString('title'),
    teams: readLineupTeams(reader),
    pointValues: LineupPointValues.fromJson(reader.readObject('pointValues')),
    slots: parsedSlots,
    fakeName: fakePlayer.name,
    fakeUnmaskedBy: fakeUnmaskedBy,
    mePoints: ended.pointsByParticipant[youId] ?? 0,
    rivalPoints: rivalId == null ? 0 : ended.pointsByParticipant[rivalId] ?? 0,
    isComplete: allTaken,
    wrongEntries: memory?.wrongEntries ?? const [],
  );
}
