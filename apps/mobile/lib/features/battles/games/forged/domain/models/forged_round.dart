import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';

part 'forged_round.freezed.dart';

enum ForgedPhase { forge, investigate, closed }

/// What each verdict is worth, sent by the server so the app keeps no copy of the rules.
class ForgedPointValues {
  const ForgedPointValues({
    this.foundAndNamed = 0,
    this.foundOnly = 0,
    this.fooled = 0,
    this.cleanCalled = 0,
  });

  final int foundAndNamed;
  final int foundOnly;
  final int fooled;
  final int cleanCalled;
}

/// Your own forge on your rival's card: a lie on [slotId], or the card sent clean.
class ForgedMyForge {
  const ForgedMyForge.lie({
    required String this.slotId,
    required this.part,
    required EntityRef this.lie,
  }) : isClean = false;
  const ForgedMyForge.clean()
    : slotId = null,
      part = ForgedPart.clean,
      lie = null,
      isClean = true;

  final String? slotId;
  final ForgedPart part;
  final EntityRef? lie;
  final bool isClean;
}

enum ForgedVerdictKind { accuse, clean }

/// A `FORGED` round (`08` §26): you forge one name on the card going to your rival, then check
/// the one forged for you. Every card, lie and judgement is the server's; the app keeps only what
/// it sent.
@freezed
abstract class ForgedRound with _$ForgedRound implements CurrentRound {
  const ForgedRound._();

  const factory ForgedRound({
    required int roundNo,
    @Default(ForgedPhase.forge) ForgedPhase phase,
    @Default(0) int cleanBluffsLeft,
    @Default(0) int lensesLeft,
    @Default(ForgedPointValues()) ForgedPointValues pointValues,

    /// The true card going to your rival, while you forge.
    ForgedCard? forgeCard,
    @Default(<String>[]) List<String> forgeableSlotIds,
    DateTime? forgeDeadlineAt,
    ForgedMyForge? myForge,

    /// The card your rival forged for you.
    ForgedCard? investigateCard,
    DateTime? investigateDeadlineAt,

    /// What the lens told you.
    ForgedPart? lens,
    ForgedVerdictKind? myVerdict,

    /// Who is done in the current phase (never what they did).
    @Default(<String>{}) Set<String> doneParticipantIds,
  }) = _ForgedRound;

  bool get hasForged => myForge != null;
  bool get hasGivenVerdict => myVerdict != null;
}
