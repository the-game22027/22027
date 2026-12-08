import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_point_values.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_teams.dart';

/// One slot of a `LINEUP` formation: where the app draws it. Names stay on the server until placed.
class LineupSlotSpec {
  const LineupSlotSpec({
    required this.slot,
    required this.line,
    required this.isCaptain,
    this.role,
  });

  /// One slot of `round:start`, the snapshot or the reveal: `{ slot, line, role, captain }`.
  factory LineupSlotSpec.fromJson(JsonObjectReader slot) => LineupSlotSpec(
    slot: slot.readInt('slot'),
    line: slot.readString('line'),
    role: slot.readOptionalString('role'),
    isCaptain: slot.readBool('captain'),
  );

  final int slot;

  /// `GK`, `DEF`, `MID` or `FWD`.
  final String line;

  /// A role code to translate (`CB`, `LW`), or null when the source only knows the line.
  final String? role;

  /// The armband: this slot's player is worth more.
  final bool isCaptain;
}

/// One slot of a `LINEUP` board as the app shows it.
class LineupSlotView {
  const LineupSlotView({required this.spec, this.placed, this.placedBy});

  final LineupSlotSpec spec;

  /// The player once his name is on the board.
  final EntityRef? placed;

  /// Who typed it; null when nobody did (a real shown name placed after the fake was found).
  final String? placedBy;

  LineupSlotView place(EntityRef player, String? by) =>
      LineupSlotView(spec: spec, placed: player, placedBy: by);
}

/// A `LINEUP` round (`08` §14): everyone fills the same XI; the first right name takes a slot.
class LineupRound extends CurrentRound {
  const LineupRound({
    required int roundNo,
    required this.title,
    required this.slots,
    required this.shown,
    required this.pointValues,
    required this.roundDeadlineAt,
    this.hintsAt,
    this.pointsByParticipant = const {},
    this.letters = const {},
    this.fake,
    this.fakeUnmaskedBy,
    this.yourLockedUntil,
    this.hasUsedYourAccusation = false,
    this.teams,
  }) : super(roundNo);

  final String title;

  /// Both teams with their logos and the match line; null from an older bundle.
  final LineupTeams? teams;
  final List<LineupSlotView> slots;
  final List<EntityRef> shown;
  final LineupPointValues pointValues;
  final DateTime roundDeadlineAt;
  final DateTime? hintsAt;

  /// This round's points per participant, as the server last sent them.
  final Map<String, int> pointsByParticipant;

  /// First letters of the empty slots once the hints are out: slot → letter.
  final Map<int, String> letters;

  /// The fake, once someone unmasked it.
  final EntityRef? fake;
  final String? fakeUnmaskedBy;

  /// From your last wrong name's ack; the server refuses `LOCKED_OUT` until then.
  final DateTime? yourLockedUntil;

  /// Typing a shown name is your one accusation of the round (DEC-80).
  final bool hasUsedYourAccusation;

  LineupRound copyWith({
    List<LineupSlotView>? slots,
    Map<String, int>? pointsByParticipant,
    Map<int, String>? letters,
    EntityRef? Function()? fake,
    String? Function()? fakeUnmaskedBy,
    DateTime? Function()? yourLockedUntil,
    bool? hasUsedYourAccusation,
  }) => LineupRound(
    roundNo: roundNo,
    title: title,
    teams: teams,
    slots: slots ?? this.slots,
    shown: shown,
    pointValues: pointValues,
    roundDeadlineAt: roundDeadlineAt,
    hintsAt: hintsAt,
    pointsByParticipant: pointsByParticipant ?? this.pointsByParticipant,
    letters: letters ?? this.letters,
    fake: fake != null ? fake() : this.fake,
    fakeUnmaskedBy: fakeUnmaskedBy != null
        ? fakeUnmaskedBy()
        : this.fakeUnmaskedBy,
    yourLockedUntil: yourLockedUntil != null
        ? yourLockedUntil()
        : this.yourLockedUntil,
    hasUsedYourAccusation: hasUsedYourAccusation ?? this.hasUsedYourAccusation,
  );
}
