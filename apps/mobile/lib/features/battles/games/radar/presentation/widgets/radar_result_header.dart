import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';

/// The head of a round result (artboard `RadarResult`): the verdict, the points and one line
/// that says why.
class RadarResultHeader extends StatelessWidget {
  const RadarResultHeader({
    required this.title,
    required this.titleColor,
    required this.points,
    required this.pointsColor,
    required this.subtitle,
    super.key,
  });

  final String title;
  final Color titleColor;
  final String points;
  final Color pointsColor;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: context.matchText.headline.copyWith(
          fontSize: 34,
          height: 1.1,
          color: titleColor,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        points,
        textAlign: TextAlign.center,
        style: context.matchText.digits.copyWith(
          fontSize: 24,
          color: pointsColor,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        subtitle,
        textAlign: TextAlign.center,
        style: context.matchText.caption.copyWith(fontSize: 13, height: 1.6),
      ),
    ],
  );
}
