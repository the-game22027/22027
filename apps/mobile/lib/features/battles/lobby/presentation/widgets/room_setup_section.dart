import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A titled block of the room setup, with a small note at the end of the title line.
class RoomSetupSection extends StatelessWidget {
  const RoomSetupSection({
    required this.title,
    required this.child,
    this.note,
    super.key,
  });

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(title, style: context.matchText.label.copyWith(fontSize: 15)),
          if (note != null)
            Text(
              note!,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
      child,
    ],
  );
}
