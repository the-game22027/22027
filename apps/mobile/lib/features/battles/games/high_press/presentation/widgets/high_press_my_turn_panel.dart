import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/high_press_round.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_turn_buttons.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// My-turn controls (`PressMyTurn`, `PressMaxDepth`): secret hand cards + Challenge / Claim buttons.
class HighPressMyTurnPanel extends StatelessWidget {
  const HighPressMyTurnPanel({
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.maxDepth,
    required this.onStackCard,
    required this.onChallenge,
    required this.onClaim,
    super.key,
  });

  final HighPressRound round;
  final String youId;
  final String rivalName;
  final int maxDepth;
  final ValueChanged<String> onStackCard;
  final VoidCallback onChallenge;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final depth = round.depth;
    final nextPot = depth < round.pots.length ? round.pots[depth] : round.pot;
    final hasHand = round.canStack && round.yourCards.isNotEmpty;
    final hint = _describeActionHint(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.highPressHandTitle,
                style: context.matchText.caption.copyWith(
                  color: NightMatchColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (depth < maxDepth)
              Text(
                l10n.highPressHandGrowPot(nextPot),
                style: context.matchText.caption,
              ),
          ],
        ),
        const SizedBox(height: MatchSpacing.small),
        if (hasHand)
          for (var i = 0; i < round.yourCards.length; i++) ...[
            if (i > 0) const SizedBox(height: MatchSpacing.small),
            HighPressDealtCardButton(
              card: round.yourCards[i],
              onTap: () => onStackCard(round.yourCards[i].cardId),
            ),
          ]
        else
          Container(
            padding: const EdgeInsetsDirectional.all(14),
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              border: Border.all(
                color: NightMatchColors.accent.withValues(alpha: 0.50),
              ),
            ),
            child: Column(
              children: [
                Text(
                  l10n.highPressMaxPressureTitle,
                  textAlign: TextAlign.center,
                  style: context.matchText.headline.copyWith(
                    fontSize: 22,
                    color: NightMatchColors.accent,
                  ),
                ),
                const SizedBox(height: MatchSpacing.tiny),
                Text(
                  depth >= maxDepth
                      ? l10n.highPressMaxDepthBody(maxDepth, rivalName)
                      : l10n.highPressMaxPressureBody,
                  textAlign: TextAlign.center,
                  style: context.matchText.caption.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
        const SizedBox(height: MatchSpacing.medium),
        Row(
          children: [
            Expanded(
              child: HighPressChallengeButton(
                label: l10n.highPressChallengeButton,
                isEnabled: round.canChallenge,
                onTap: onChallenge,
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: HighPressClaimButton(
                label: l10n.highPressClaimButton,
                isEnabled: round.canClaim,
                onTap: onClaim,
              ),
            ),
          ],
        ),
        const SizedBox(height: MatchSpacing.small),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: context.matchText.caption.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }

  String _describeActionHint(AppLocalizations l10n) {
    final lastAddedBy = round.stack.lastOrNull?.addedBy;
    final base = !round.canChallenge
        ? (lastAddedBy == null
              ? l10n.highPressActionHintBase(rivalName)
              : l10n.highPressActionHintOwnCard(rivalName))
        : l10n.highPressActionHintDefault(rivalName);
    final claimMin = round.claimMinDepth ?? 3;
    if (round.depth < claimMin) {
      return '$base ${l10n.highPressActionHintClaimDepth(claimMin)}';
    }
    if ((round.claimsLeft[youId] ?? 1) < 1) {
      return '$base ${l10n.highPressActionHintClaimUsed}';
    }
    return base;
  }
}
