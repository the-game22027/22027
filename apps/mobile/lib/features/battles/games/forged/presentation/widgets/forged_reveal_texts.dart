import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_reveal.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_world.dart';

/// How your verdict went (artboard `ForgedPlay`, `revealFound` and `revealFooled`).
enum ForgedVerdictLook {
  found,
  sniffed,
  missed,
  cleanRight,
  cleanWrong,
  bluffed,
  timeout,
}

ForgedVerdictLook findVerdictLook(ForgedRevealCard card) =>
    switch (card.outcome) {
      ForgedOutcome.foundAndNamed => ForgedVerdictLook.found,
      ForgedOutcome.foundOnly => ForgedVerdictLook.sniffed,
      ForgedOutcome.cleanCalled => ForgedVerdictLook.cleanRight,
      ForgedOutcome.fooled => switch (card.verdict.kind) {
        null => ForgedVerdictLook.timeout,
        _ when card.lie == null => ForgedVerdictLook.bluffed,
        ForgedVerdictKind.clean => ForgedVerdictLook.cleanWrong,
        ForgedVerdictKind.accuse => ForgedVerdictLook.missed,
      },
    };

/// The reveal's words for the card you investigated ([mine]) and the one you forged ([theirs]).
class ForgedRevealTexts {
  const ForgedRevealTexts(this.texts, this.rivalName);

  final ForgedTexts texts;
  final String rivalName;

  bool didIWin(ForgedRevealCard mine) => mine.investigatorPoints > 0;

  ForgedMode worldModeOf(ForgedRevealCard mine) => !didIWin(mine)
      ? ForgedMode.fooled
      : mine.outcome == ForgedOutcome.cleanCalled
      ? ForgedMode.clean
      : ForgedMode.found;

  String title(ForgedRevealCard mine) {
    final l10n = texts.l10n;
    return switch (findVerdictLook(mine)) {
      ForgedVerdictLook.found => l10n.forgedVerdictFound,
      ForgedVerdictLook.sniffed => l10n.forgedVerdictSniffed,
      ForgedVerdictLook.missed => l10n.forgedVerdictMissed,
      ForgedVerdictLook.cleanRight => l10n.forgedVerdictCleanRight,
      ForgedVerdictLook.cleanWrong => l10n.forgedVerdictCleanWrong,
      ForgedVerdictLook.bluffed => l10n.forgedVerdictBluffed(rivalName),
      ForgedVerdictLook.timeout => l10n.forgedVerdictTimeout,
    };
  }

  Color titleColor(ForgedRevealCard mine) =>
      didIWin(mine) ? NightMatchColors.right : NightMatchColors.wrong;

  String points(ForgedRevealCard mine) => didIWin(mine)
      ? texts.l10n.forgedPointsMe(mine.investigatorPoints)
      : texts.l10n.forgedPointsRival(mine.forgerPoints, rivalName);

  /// What the rival did to your card, in words.
  String line(ForgedRevealCard mine) {
    final l10n = texts.l10n;
    final look = findVerdictLook(mine);
    final lie = mine.lie;
    if (lie == null) {
      return switch (look) {
        ForgedVerdictLook.bluffed => l10n.forgedLineBluffed(rivalName),
        ForgedVerdictLook.cleanRight => l10n.forgedLineCleanRight(rivalName),
        _ => '',
      };
    }
    final truth =
        lie.truth?.name ?? mine.card.findNameOfSlot(lie.slotId)?.name ?? '';
    final kind = findForgedSlotKind(lie.slotId);
    final isStarter = kind == ForgedSlotKind.starter;
    return switch (look) {
      ForgedVerdictLook.found =>
        isStarter
            ? l10n.forgedLineFoundStarter(rivalName, lie.lie.name, truth)
            : l10n.forgedLineFound(
                rivalName,
                texts.kindLabel(kind),
                lie.lie.name,
              ),
      ForgedVerdictLook.sniffed => l10n.forgedLineSniffed(truth),
      _ =>
        isStarter
            ? l10n.forgedLineMissedStarter(rivalName, truth, lie.lie.name)
            : l10n.forgedLineMissed(
                rivalName,
                texts.kindLabel(kind),
                truth,
                lie.lie.name,
              ),
    };
  }

  /// Your forge on the card the rival investigated, as the summary at the bottom says it.
  String myForge(ForgedRevealCard theirs) => texts.describeForge(
    theirs.card,
    theirs.lie?.slotId,
    theirs.lie?.lie.name,
  );

  /// What the rival said about the card you forged.
  String rivalCall(ForgedRevealCard theirs) {
    final l10n = texts.l10n;
    final verdict = theirs.verdict;
    switch (verdict.kind) {
      case ForgedVerdictKind.clean:
        return l10n.forgedRivalSaidClean;
      case null:
        return l10n.forgedRivalTimedOut;
      case ForgedVerdictKind.accuse:
        final slotId = verdict.slotId ?? '';
        final accused = slotId == theirs.lie?.slotId
            ? theirs.lie!.lie.name
            : theirs.card.findNameOfSlot(slotId)?.name ?? '';
        final typed = verdict.truth?.name;
        return typed == null
            ? l10n.forgedRivalAccused(accused)
            : l10n.forgedRivalAccusedTyped(accused, typed);
    }
  }

  String rivalResult(ForgedRevealCard theirs) => theirs.investigatorPoints > 0
      ? texts.l10n.forgedOtherCaught(rivalName, theirs.investigatorPoints)
      : texts.l10n.forgedOtherFooled(theirs.forgerPoints);
}
