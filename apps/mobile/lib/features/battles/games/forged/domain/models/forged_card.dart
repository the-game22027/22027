import 'package:the_game/core/models/entity_ref.dart';

/// The part of a card a lie was put in (`08` §26.5); [clean] only as a lens answer.
enum ForgedPart { goals, lineup, captain, clean, unknown }

ForgedPart findForgedPartByCode(String? code) => switch (code) {
  'GOALS' => ForgedPart.goals,
  'LINEUP' => ForgedPart.lineup,
  'CAPTAIN' => ForgedPart.captain,
  'CLEAN' => ForgedPart.clean,
  _ => ForgedPart.unknown,
};

enum ForgedTeam { home, away }

/// One goal on a card. Its scorer's slot is `G<index>S`, its assister's `G<index>A`
/// (`08` §26.2); an own goal is shown but never forged.
class ForgedGoal {
  const ForgedGoal({
    required this.index,
    required this.minute,
    required this.team,
    required this.scorer,
    required this.isPenalty,
    required this.isOwnGoal,
    this.assist,
  });

  final int index;
  final int minute;
  final ForgedTeam team;
  final EntityRef scorer;
  final EntityRef? assist;
  final bool isPenalty;
  final bool isOwnGoal;

  String get scorerSlotId => 'G${index}S';
  String get assistSlotId => 'G${index}A';
}

/// A starter, with the slot id the server gave it (`H3`, `A7`).
class ForgedStarter {
  const ForgedStarter({
    required this.slotId,
    required this.player,
    required this.line,
    required this.isCaptain,
    this.shirtNumber,
  });

  final String slotId;
  final EntityRef player;
  final int? shirtNumber;

  /// `GK`, `DEF`, `MID` or `FWD`.
  final String line;
  final bool isCaptain;
}

class ForgedLineup {
  const ForgedLineup({
    required this.starters,
    required this.bench,
    this.benchLines = const [],
    this.benchRoles = const [],
  });

  final List<ForgedStarter> starters;
  final List<EntityRef> bench;

  /// Each bench player's line (`GK`, `DEF`, `MID`, `FWD`), in [bench] order; null when unknown.
  final List<String?> benchLines;

  /// Each bench player's short role (CB, LW, ...), in [bench] order; null when unknown.
  final List<String?> benchRoles;

  String? findBenchRoleAt(int index) =>
      index < benchRoles.length ? benchRoles[index] : null;

  String? findBenchLineAt(int index) =>
      index < benchLines.length ? benchLines[index] : null;
}

/// A real match card as the server sent it, in the viewer's language (`WEBSOCKET.md` §4.3). The
/// app shows it as it is: it never knows whether a name on it is the lie.
class ForgedCard {
  const ForgedCard({
    required this.title,
    required this.home,
    required this.away,
    required this.homeGoals,
    required this.awayGoals,
    required this.goals,
    required this.homeLineup,
    required this.awayLineup,
    this.date,
    this.homeLogoUrl,
    this.awayLogoUrl,
    this.isExtraTime = false,
    this.shootoutHome,
    this.shootoutAway,
  });

  final String title;
  final String? date;

  /// The clubs' crests, null when the server has none (an older bundle).
  final String? homeLogoUrl;
  final String? awayLogoUrl;
  final EntityRef home;
  final EntityRef away;
  final int homeGoals;
  final int awayGoals;
  final bool isExtraTime;
  final int? shootoutHome;
  final int? shootoutAway;
  final List<ForgedGoal> goals;
  final ForgedLineup homeLineup;
  final ForgedLineup awayLineup;

  String? logoUrlOf(ForgedTeam team) =>
      team == ForgedTeam.home ? homeLogoUrl : awayLogoUrl;

  ForgedLineup lineupOf(ForgedTeam team) =>
      team == ForgedTeam.home ? homeLineup : awayLineup;

  /// The captain slot of a side: where a forged armband is accused.
  static String captainSlotIdOf(ForgedTeam team) =>
      team == ForgedTeam.home ? 'HC' : 'AC';

  /// The name a slot shows on this card, or null for an unknown slot.
  EntityRef? findNameOfSlot(String slotId) {
    if (slotId == 'SC') {
      return EntityRef(entityId: 'SC', name: '$homeGoals-$awayGoals');
    }
    for (final goal in goals) {
      if (slotId == goal.scorerSlotId) return goal.scorer;
      if (slotId == goal.assistSlotId) return goal.assist;
    }
    for (final team in ForgedTeam.values) {
      final starters = lineupOf(team).starters;
      if (slotId == captainSlotIdOf(team)) {
        return starters.where((s) => s.isCaptain).firstOrNull?.player;
      }
      final starter = starters.where((s) => s.slotId == slotId).firstOrNull;
      if (starter != null) return starter.player;
    }
    return null;
  }
}
