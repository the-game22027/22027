import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Rival-on-turn card (`PressRivalTurn.dc.html`): 3 face-down striped cards.
class HighPressRivalTurnCard extends StatelessWidget {
  const HighPressRivalTurnCard({required this.rivalName, super.key});

  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.40),
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.highPressRivalTurnTitle(rivalName),
            textAlign: TextAlign.center,
            style: context.matchText.label.copyWith(
              color: NightMatchColors.rival,
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _FaceDownCard(lift: 0),
              SizedBox(width: MatchSpacing.small),
              _FaceDownCard(lift: -6),
              SizedBox(width: MatchSpacing.small),
              _FaceDownCard(lift: 0),
            ],
          ),
          const SizedBox(height: MatchSpacing.medium),
          Text(
            l10n.highPressRivalTurnBody,
            textAlign: TextAlign.center,
            style: context.matchText.caption,
          ),
        ],
      ),
    );
  }
}

class _FaceDownCard extends StatelessWidget {
  const _FaceDownCard({required this.lift});

  final double lift;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, lift),
    child: Container(
      width: 64,
      height: 82,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            NightMatchColors.raised,
            NightMatchColors.raisedHigh,
            NightMatchColors.raised,
          ],
        ),
        borderRadius: BorderRadius.circular(MatchRadius.small),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
    ),
  );
}

/// Proving-phase card (`PressChallenged.dc.html` & `PressRivalProving.dc.html`).
class HighPressProvingCard extends StatelessWidget {
  const HighPressProvingCard({
    required this.kind,
    required this.iAmProving,
    required this.rivalName,
    required this.pot,
    super.key,
  });

  final PressProofKind kind;
  final bool iAmProving;
  final String rivalName;
  final int pot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (iAmProving) {
      final title = kind == PressProofKind.claim
          ? l10n.highPressProveClaimTitle
          : l10n.highPressProveChallengedTitle(rivalName);
      return Container(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.large),
          border: Border.all(color: NightMatchColors.ink, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.matchText.headline.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.highPressProveBody(rivalName),
              style: context.matchText.caption.copyWith(fontSize: 12.5),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.highPressAtStake(pot),
              style: context.matchText.label.copyWith(
                color: NightMatchColors.accent,
              ),
            ),
          ],
        ),
      );
    }
    final rivalTitle = kind == PressProofKind.claim
        ? l10n.highPressRivalProveClaimTitle(rivalName)
        : l10n.highPressRivalProveChallengedTitle(rivalName);
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            rivalTitle,
            textAlign: TextAlign.center,
            style: context.matchText.headline.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final alpha in const [1.0, 0.6, 0.3]) ...[
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsetsDirectional.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: NightMatchColors.rival.withValues(alpha: alpha),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.highPressRivalProvingBody(rivalName, pot),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
