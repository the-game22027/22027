import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';

/// What a slot of a card holds (`08` §26.2): `G<i>S`, `G<i>A`, `H<j>` / `A<j>`, `HC` / `AC`.
enum ForgedSlotKind { scorer, assist, starter, captain, score }

/// The slot of the final score: it is forged with two numbers, not a name.
const forgedScoreSlotId = 'SC';

final _goalSlot = RegExp(r'^G(\d+)([SA])$');

ForgedSlotKind findForgedSlotKind(String slotId) {
  if (slotId == forgedScoreSlotId) return ForgedSlotKind.score;
  final goal = _goalSlot.firstMatch(slotId);
  if (goal != null) {
    return goal.group(2) == 'S' ? ForgedSlotKind.scorer : ForgedSlotKind.assist;
  }
  if (slotId == 'HC' || slotId == 'AC') return ForgedSlotKind.captain;
  return ForgedSlotKind.starter;
}

/// The team a slot belongs to on [card]: a goal's team for its scorer and assister.
ForgedTeam? findTeamOfSlot(ForgedCard card, String slotId) {
  final goal = _goalSlot.firstMatch(slotId);
  if (goal != null) {
    final index = int.parse(goal.group(1)!);
    return index < card.goals.length ? card.goals[index].team : null;
  }
  if (slotId.startsWith('H')) return ForgedTeam.home;
  if (slotId.startsWith('A')) return ForgedTeam.away;
  return null;
}

/// The starter slot of a side's captain: never forged itself, the armband is (`HC` / `AC`).
String? findCaptainStarterSlotId(ForgedCard card, ForgedTeam team) => card
    .lineupOf(team)
    .starters
    .where((starter) => starter.isCaptain)
    .firstOrNull
    ?.slotId;

/// The part of the card a slot sits in, as the lens names it.
ForgedPart findPartOfSlot(String slotId) =>
    switch (findForgedSlotKind(slotId)) {
      ForgedSlotKind.scorer ||
      ForgedSlotKind.assist ||
      ForgedSlotKind.score => ForgedPart.goals,
      ForgedSlotKind.starter => ForgedPart.lineup,
      ForgedSlotKind.captain => ForgedPart.captain,
    };
