import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_reveal.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_play_body.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_reveal_parts.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_reveal_texts.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// `ForgedCaught` and `ForgedFooled`: your card with the lie struck through and the truth beside
/// it, your verdict, and what happened to the card you forged. All from `round:result`.
class ForgedRevealView extends StatelessWidget {
  const ForgedRevealView({
    required this.battle,
    required this.mine,
    required this.rivalName,
    super.key,
    this.theirs,
  });

  final BattleState battle;

  /// The card you investigated.
  final ForgedRevealCard mine;

  /// The card you forged, which your rival investigated.
  final ForgedRevealCard? theirs;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final texts = ForgedRevealTexts(ForgedTexts(l10n), rivalName);
    final lie = mine.lie;
    final liedTeam = lie == null ? null : findTeamOfSlot(mine.card, lie.slotId);
    final marks = ForgedCardMarks(
      shownNames: {if (lie != null) lie.slotId: lie.lie},
      forgedSlotId: lie?.slotId,
      forgedTruth: lie == null
          ? null
          : lie.truth ?? mine.card.findNameOfSlot(lie.slotId),
      ringSlotId: mine.verdict.slotId,
    );
    final other = theirs;
    return BattleScaffold(
      world: ForgedWorld(
        mode: texts.worldModeOf(mine),
        stampText: switch (texts.worldModeOf(mine)) {
          ForgedMode.found => l10n.forgedStampFound,
          ForgedMode.clean => l10n.forgedStampClean,
          _ => l10n.forgedStampForged,
        },
      ),
      bar: BattleBarOfState(battle: battle),
      body: ForgedPlayBody(
        top: ForgedVerdictHeader(
          title: texts.title(mine),
          titleColor: texts.titleColor(mine),
          points: texts.points(mine),
          pointsColor: texts.didIWin(mine)
              ? NightMatchColors.accent
              : NightMatchColors.rival,
          line: texts.line(mine),
        ),
        cardBuilder: (viewportHeight) => ForgedCardView(
          viewportHeight: viewportHeight,
          card: mine.card,
          marks: marks,
          initialTeam:
              lie != null &&
                  findForgedSlotKind(lie.slotId) != ForgedSlotKind.scorer &&
                  findForgedSlotKind(lie.slotId) != ForgedSlotKind.assist
              ? liedTeam ?? ForgedTeam.home
              : ForgedTeam.home,
          edge: (lie == null ? NightMatchColors.right : NightMatchColors.wrong)
              .withValues(alpha: .55),
          semanticLabel: l10n.forgedCardLabelInvestigate(rivalName),
          stamp: lie == null
              ? (text: l10n.forgedStampClean, color: NightMatchColors.right)
              : (text: l10n.forgedStampForged, color: NightMatchColors.wrong),
        ),
      ),
      answerBar: other == null
          ? null
          : ForgedOtherCardSummary(
              title: l10n.forgedOtherTitle(rivalName, other.card.title),
              myLabel: other.lie?.isAuto ?? false
                  ? l10n.forgedOtherAuto
                  : l10n.forgedOtherYou,
              myForge: texts.myForge(other),
              rivalLabel: l10n.forgedOtherRivalLabel(rivalName),
              rivalCall: texts.rivalCall(other),
              result: texts.rivalResult(other),
              isRivalRight: other.investigatorPoints > 0,
            ),
    );
  }
}
