import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One hidden player on the result (artboard `RadarResult`): who hid him, his name and a detail
/// line. [detail] is null when the server did not send the facts to write one.
class RadarResultPlayer extends StatelessWidget {
  const RadarResultPlayer({
    required this.heading,
    required this.name,
    required this.edge,
    this.detail,
    super.key,
  });

  final String heading;
  final String name;
  final String? detail;
  final Color edge;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 12,
      vertical: 10,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: edge.withValues(alpha: 0.4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: context.matchText.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: edge,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          name,
          style: context.matchText.headline.copyWith(fontSize: 22, height: 1.2),
        ),
        if (detail != null) ...[
          const SizedBox(height: 2),
          Text(
            detail!,
            style: context.matchText.caption.copyWith(fontSize: 11),
          ),
        ],
      ],
    ),
  );
}
