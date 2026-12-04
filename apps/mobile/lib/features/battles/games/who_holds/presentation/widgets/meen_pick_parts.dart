import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Two condition cards shown side by side while writing a pick (`MeenPick.dc.html`).
class MeenConditionsGrid extends StatelessWidget {
  const MeenConditionsGrid({required this.conditions, super.key});

  final List<WhoHoldsCondition> conditions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (var i = 0; i < conditions.length; i++) ...[
          if (i > 0) const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 88),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: NightMatchColors.card,
                borderRadius: BorderRadius.circular(MatchSpacing.large),
                border: Border.all(
                  color: NightMatchColors.yellowCard.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.whoHoldsPickConditionLabel(i + 1),
                    style: context.matchText.caption.copyWith(fontSize: 11.5),
                  ),
                  const SizedBox(height: MatchSpacing.tiny),
                  Text(
                    conditions[i].label,
                    style: context.matchText.headline.copyWith(
                      fontSize: 21,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Server refusal alert for one of the five pick refusal codes (`MeenPick.dc.html`).
class MeenRefusalBanner extends StatelessWidget {
  const MeenRefusalBanner({
    required this.refusal,
    required this.conditions,
    super.key,
  });

  final WhoHoldsPickResult refusal;
  final List<WhoHoldsCondition> conditions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, body) = describePickRefusal(refusal, conditions, l10n);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: NightMatchColors.wrong.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(MatchSpacing.large),
          border: Border.all(
            color: NightMatchColors.wrong.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.matchText.label.copyWith(
                fontSize: 15,
                color: NightMatchColors.wrong,
              ),
            ),
            const SizedBox(height: MatchSpacing.tiny),
            Text(
              body,
              style: context.matchText.body.copyWith(fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

(String, String) describePickRefusal(
  WhoHoldsPickResult refusal,
  List<WhoHoldsCondition> conditions,
  AppLocalizations l10n,
) {
  final player = refusal.typedText;
  return switch (refusal.refusalCode) {
    'PLAYER_MISSES_CONDITION' => (
      l10n.whoHoldsRefusalConditionTitle(
        player,
        refusal.missingConditions.isNotEmpty &&
                refusal.missingConditions.first < conditions.length
            ? conditions[refusal.missingConditions.first].label
            : conditions.firstOrNull?.label ?? '',
      ),
      l10n.whoHoldsRefusalConditionBody,
    ),
    'PLAYER_FACTS_INCOMPLETE' => (
      l10n.whoHoldsRefusalFactsTitle(player),
      l10n.whoHoldsRefusalFactsBody,
    ),
    'PLAYER_TAKEN' => (
      l10n.whoHoldsRefusalTakenTitle(player),
      l10n.whoHoldsRefusalTakenBody,
    ),
    'PLAYER_TOO_OBSCURE' => (
      l10n.whoHoldsRefusalObscureTitle(player),
      l10n.whoHoldsRefusalObscureBody,
    ),
    _ => (
      l10n.whoHoldsRefusalUnknownTitle(player),
      l10n.whoHoldsRefusalUnknownBody,
    ),
  };
}
