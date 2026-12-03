import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_card_score.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Every state of a match card on the matches tab and onboarding.
enum MatchCardState { open, predicted, live, finished, postponed, cancelled }

/// Compact match card: kickoff + status pill, two sleek team rows with inline steppers or scores,
/// and the prediction/status footer. Takes plain values and callbacks (ADR-0030).
class MatchCard extends StatelessWidget {
  const MatchCard({
    required this.state,
    required this.homeName,
    required this.awayName,
    required this.homeCode,
    required this.awayCode,
    required this.kickoffLabel,
    this.homeCrestUrl,
    this.awayCrestUrl,
    required this.pillLabel,
    required this.footerText,
    this.homeScoreText = '–',
    this.awayScoreText = '–',
    this.versusLabel = 'ضد',
    this.plusHomeTooltip,
    this.minusHomeTooltip,
    this.plusAwayTooltip,
    this.minusAwayTooltip,
    this.onIncrementHome,
    this.onDecrementHome,
    this.onIncrementAway,
    this.onDecrementAway,
    this.onTap,
    super.key,
  });

  final MatchCardState state;
  final String homeName;
  final String awayName;
  final String homeCode;
  final String awayCode;
  final String? homeCrestUrl;
  final String? awayCrestUrl;
  final String kickoffLabel;
  final String pillLabel;
  final String footerText;
  final String homeScoreText;
  final String awayScoreText;
  final String versusLabel;
  final String? plusHomeTooltip;
  final String? minusHomeTooltip;
  final String? plusAwayTooltip;
  final String? minusAwayTooltip;
  final VoidCallback? onIncrementHome;
  final VoidCallback? onDecrementHome;
  final VoidCallback? onIncrementAway;
  final VoidCallback? onDecrementAway;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pillColor = switch (state) {
      MatchCardState.predicted => NightMatchColors.right,
      MatchCardState.live => NightMatchColors.wrong,
      MatchCardState.postponed => NightMatchColors.yellowCard,
      MatchCardState.open ||
      MatchCardState.finished ||
      MatchCardState.cancelled => NightMatchColors.muted,
    };
    final hasDot =
        state == MatchCardState.predicted || state == MatchCardState.live;
    final footerColor = switch (state) {
      MatchCardState.finished => NightMatchColors.accent,
      MatchCardState.postponed => NightMatchColors.yellowCard,
      _ => NightMatchColors.muted,
    };
    final borderColor = state == MatchCardState.live
        ? NightMatchColors.wrong
        : NightMatchColors.line;
    return Opacity(
      opacity: state == MatchCardState.cancelled ? 0.6 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.large),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: PressableSurface(
            onTap: onTap,
            borderRadius: BorderRadius.circular(MatchRadius.large),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 9),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          kickoffLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.matchText.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: MatchSpacing.small),
                      Pill(
                        label: pillLabel,
                        color: pillColor,
                        dotColor: hasDot ? pillColor : null,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: MatchSpacing.small),
                  MatchCardScoreBody(card: this),
                  const SizedBox(height: 8),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.faintLine,
                    ),
                    child: SizedBox(height: 1),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    footerText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.matchText.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.35,
                      color: footerColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
