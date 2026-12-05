import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The verdict on top of the reveal (artboard `ForgedPlay`, `revealFound` / `revealFooled`):
/// a big title, the points and one line on what the rival did.
class ForgedVerdictHeader extends StatelessWidget {
  const ForgedVerdictHeader({
    required this.title,
    required this.titleColor,
    required this.points,
    required this.pointsColor,
    required this.line,
    super.key,
  });

  final String title;
  final Color titleColor;
  final String points;
  final Color pointsColor;
  final String line;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.matchText.headline.copyWith(
            fontSize: 32,
            height: 1.15,
            color: titleColor,
          ),
        ),
        Text(
          points,
          style: context.matchText.digits.copyWith(
            fontSize: 20,
            color: pointsColor,
          ),
        ),
        if (line.isNotEmpty)
          Text(
            line,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
      ],
    ),
  );
}

/// The other card at the bottom of the reveal: what you did to your rival's card, what they
/// said, and who got the points.
class ForgedOtherCardSummary extends StatelessWidget {
  const ForgedOtherCardSummary({
    required this.title,
    required this.myLabel,
    required this.myForge,
    required this.rivalLabel,
    required this.rivalCall,
    required this.result,
    required this.isRivalRight,
    super.key,
  });

  final String title;
  final String myLabel;
  final String myForge;
  final String rivalLabel;
  final String rivalCall;
  final String result;
  final bool isRivalRight;

  @override
  Widget build(BuildContext context) {
    final body = context.matchText.body.copyWith(fontSize: 12.5, height: 1.5);
    final bold = body.copyWith(fontWeight: FontWeight.w600);
    return Container(
      margin: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.screenGutter,
        0,
        MatchSpacing.screenGutter,
        MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
      ),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NightMatchColors.line.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.matchText.caption.copyWith(fontSize: 11)),
          const SizedBox(height: 3),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$myLabel ',
                  style: bold.copyWith(color: NightMatchColors.accent),
                ),
                TextSpan(text: myForge),
              ],
            ),
            style: body,
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$rivalLabel ',
                  style: bold.copyWith(color: NightMatchColors.rival),
                ),
                TextSpan(text: rivalCall),
              ],
            ),
            style: body,
          ),
          Text(
            result,
            style: bold.copyWith(
              color: isRivalRight
                  ? NightMatchColors.wrong
                  : NightMatchColors.right,
            ),
          ),
        ],
      ),
    );
  }
}
