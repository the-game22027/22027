import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/presentation/widgets/home_match_card_score.dart';

/// Every state of `design/preview/project/MatchCard.dc.html`.
enum HomeMatchCardState {
  open,
  predicted,
  live,
  finished,
  postponed,
  cancelled,
}

/// Feature-local `MatchCard` for `lib/features/home/` (matches `MatchCard.dc.html` 1-to-1 without
/// cross-feature imports until Orchestrator promotes `MatchCard` to `lib/core/design/components/`).
class HomeMatchCard extends StatelessWidget {
  const HomeMatchCard({
    required this.state,
    required this.homeName,
    required this.awayName,
    required this.homeCode,
    required this.awayCode,
    required this.kickoffLabel,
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

  final HomeMatchCardState state;
  final String homeName;
  final String awayName;
  final String homeCode;
  final String awayCode;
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
      HomeMatchCardState.predicted => NightMatchColors.right,
      HomeMatchCardState.live => NightMatchColors.wrong,
      HomeMatchCardState.postponed => NightMatchColors.yellowCard,
      HomeMatchCardState.open ||
      HomeMatchCardState.finished ||
      HomeMatchCardState.cancelled => NightMatchColors.muted,
    };
    final hasDot =
        state == HomeMatchCardState.predicted ||
        state == HomeMatchCardState.live;
    final footerColor = switch (state) {
      HomeMatchCardState.finished => NightMatchColors.amber,
      HomeMatchCardState.postponed => NightMatchColors.yellowCard,
      _ => NightMatchColors.muted,
    };
    final borderColor = state == HomeMatchCardState.live
        ? NightMatchColors.wrong
        : NightMatchColors.line;
    final card = Opacity(
      opacity: state == HomeMatchCardState.cancelled ? 0.6 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.card),
          border: Border.all(color: borderColor),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.large,
            vertical: 14,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    kickoffLabel,
                    style: context.matchText.caption.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Pill(
                    label: pillLabel,
                    color: pillColor,
                    dotColor: hasDot ? pillColor : null,
                  ),
                ],
              ),
              const SizedBox(height: MatchSpacing.medium),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TeamBadge(code: homeCode, name: homeName),
                  HomeMatchCardScoreCenter(card: this),
                  _TeamBadge(code: awayCode, name: awayName),
                ],
              ),
              const SizedBox(height: MatchSpacing.medium),
              Text(
                footerText,
                style: context.matchText.caption.copyWith(color: footerColor),
              ),
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return card;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: card,
    );
  }
}

class _TeamBadge extends StatelessWidget {
  const _TeamBadge({required this.code, required this.name});

  final String code;
  final String name;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 96,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: NightMatchColors.raisedHigh,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            code,
            style: context.matchText.caption.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          textAlign: TextAlign.center,
          style: context.matchText.label.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
