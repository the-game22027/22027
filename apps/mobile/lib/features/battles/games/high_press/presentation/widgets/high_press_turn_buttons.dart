import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_pot_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Secret dealt-hand button that stacks one card on the table (`PressMyTurn`).
class HighPressDealtCardButton extends StatelessWidget {
  const HighPressDealtCardButton({
    required this.card,
    required this.onTap,
    super.key,
  });

  final PressCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: NightMatchColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        side: BorderSide(
          color: NightMatchColors.accent.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: InkWell(
        key: Key('press-card-${card.cardId}'),
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium,
            vertical: MatchSpacing.small,
          ),
          child: Row(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 42),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MatchSpacing.small,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: NightMatchColors.raisedHigh,
                  borderRadius: BorderRadius.circular(MatchRadius.pill),
                ),
                child: Text(
                  translatePressGroup(card.group, l10n),
                  textAlign: TextAlign.center,
                  style: context.matchText.caption.copyWith(fontSize: 11),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(card.label, style: context.matchText.label)),
              Text(
                l10n.highPressStackAction,
                style: context.matchText.caption.copyWith(
                  color: NightMatchColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Primary accent `اتحداه!` button (`PressMyTurn`, `PressMaxDepth`).
class HighPressChallengeButton extends StatelessWidget {
  const HighPressChallengeButton({
    required this.label,
    required this.isEnabled,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: Material(
      color: isEnabled ? NightMatchColors.accent : NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      child: InkWell(
        key: const Key('press-challenge'),
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        onTap: isEnabled ? onTap : null,
        child: Center(
          child: Text(
            label,
            style: context.matchText.headline.copyWith(
              fontSize: 24,
              color: isEnabled
                  ? NightMatchColors.onAccent
                  : NightMatchColors.muted,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Secondary outlined `أنا هقول اسم` button (`PressMyTurn`, `PressMaxDepth`).
class HighPressClaimButton extends StatelessWidget {
  const HighPressClaimButton({
    required this.label,
    required this.isEnabled,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: Material(
      color: NightMatchColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        side: BorderSide(
          color: isEnabled ? NightMatchColors.accent : NightMatchColors.line,
          width: isEnabled ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        key: const Key('press-claim'),
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        onTap: isEnabled ? onTap : null,
        child: Center(
          child: Text(
            label,
            style: context.matchText.label.copyWith(
              fontSize: 14.5,
              color: isEnabled
                  ? NightMatchColors.accent
                  : NightMatchColors.muted,
            ),
          ),
        ),
      ),
    ),
  );
}
