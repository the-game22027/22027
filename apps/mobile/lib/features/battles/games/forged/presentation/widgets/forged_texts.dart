import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/actions/forged_actions.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The words of مضروبة built from a card and a slot: what a name is, what to type, why a forge
/// was refused (artboard `ForgedPlay`).
class ForgedTexts {
  const ForgedTexts(this.l10n);

  factory ForgedTexts.of(BuildContext context) =>
      ForgedTexts(AppLocalizations.of(context));

  final AppLocalizations l10n;

  String kindLabel(ForgedSlotKind kind) => switch (kind) {
    ForgedSlotKind.scorer => l10n.forgedKindScorer,
    ForgedSlotKind.assist => l10n.forgedKindAssist,
    ForgedSlotKind.starter => l10n.forgedKindStarter,
    ForgedSlotKind.captain => l10n.forgedKindCaptain,
    ForgedSlotKind.score => l10n.forgedKindScore,
  };

  String partLabel(ForgedPart part) => switch (part) {
    ForgedPart.goals => l10n.forgedGoals,
    ForgedPart.lineup => l10n.forgedStarters,
    ForgedPart.captain => l10n.forgedCaptain,
    ForgedPart.clean || ForgedPart.unknown => '',
  };

  String describeChip(ForgedSlotKind kind, String name) =>
      l10n.forgedChipLabel(kindLabel(kind), name);

  String teamName(ForgedCard card, String slotId) =>
      switch (findTeamOfSlot(card, slotId)) {
        ForgedTeam.home => card.home.name,
        ForgedTeam.away => card.away.name,
        null => '',
      };

  /// Above the field while you forge [slotId]: what it was and whom you may write instead.
  String forgePrompt(ForgedCard card, String slotId) {
    final truth = card.findNameOfSlot(slotId)?.name ?? '';
    final team = teamName(card, slotId);
    return switch (findForgedSlotKind(slotId)) {
      ForgedSlotKind.starter => l10n.forgedForgePromptBench(truth, team),
      ForgedSlotKind.captain => l10n.forgedForgePromptCaptain(truth, team),
      ForgedSlotKind.score => l10n.forgedForgePromptScore(truth),
      _ => l10n.forgedForgePromptGoal(truth, team),
    };
  }

  /// Why the server refused a forge of [slotId], or null when it was accepted.
  String? forgeError(
    ForgedForgeOutcome outcome,
    ForgedCard card,
    String slotId,
  ) {
    final team = teamName(card, slotId);
    final kind = findForgedSlotKind(slotId);
    return switch (outcome) {
      ForgedForgeOutcome.accepted => null,
      ForgedForgeOutcome.captainCannotBeSwapped => l10n.forgedErrorCaptainSlot,
      ForgedForgeOutcome.lieNotInMatch => switch (kind) {
        ForgedSlotKind.starter => l10n.forgedErrorNotOnBench(team),
        ForgedSlotKind.captain => l10n.forgedErrorCaptainNotStarter,
        ForgedSlotKind.score => l10n.forgedErrorScoreInvalid,
        _ => l10n.forgedErrorNotInMatch(team),
      },
      ForgedForgeOutcome.lieIsTheTruth => l10n.forgedErrorIsTruth,
      ForgedForgeOutcome.wrongPosition => l10n.forgedErrorWrongPosition,
      ForgedForgeOutcome.notForgeable => l10n.forgedErrorNotForgeable,
      ForgedForgeOutcome.noToolLeft => l10n.forgedErrorNoTool,
      ForgedForgeOutcome.refused => l10n.forgedErrorRefused,
    };
  }

  /// Your own forge in one line: «سبته نضيف», or what became what.
  String describeForge(ForgedCard card, String? slotId, String? lie) {
    if (slotId == null || lie == null) return l10n.forgedDescribeClean;
    final truth = card.findNameOfSlot(slotId)?.name ?? '';
    final kind = findForgedSlotKind(slotId);
    return kind == ForgedSlotKind.starter
        ? l10n.forgedDescribeStarter(truth, lie)
        : l10n.forgedDescribeSwap(kindLabel(kind), truth, lie);
  }

  String lensLine(ForgedPart part) => part == ForgedPart.clean
      ? l10n.forgedLensClean
      : l10n.forgedLensPart(partLabel(part));
}
