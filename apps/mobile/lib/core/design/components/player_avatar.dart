import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A player's initials in a circle (no photos yet). [isMe] colours them accent; [isOnline] adds the
/// green dot of friends' online status.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    required this.initials,
    this.size = MatchSizes.avatar,
    this.isMe = false,
    this.isOnline = false,
    super.key,
  });

  final String initials;
  final double size;
  final bool isMe;
  final bool isOnline;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: NightMatchColors.raisedHigh,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              initials,
              style: context.matchText.label.copyWith(
                fontSize: size * 0.36,
                color: isMe ? NightMatchColors.accent : NightMatchColors.ink,
              ),
            ),
          ),
        ),
        if (isOnline)
          PositionedDirectional(
            bottom: -1,
            end: -1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.right,
                shape: BoxShape.circle,
                border: Border.all(color: NightMatchColors.card, width: 2),
              ),
              child: SizedBox.square(dimension: size * 0.3),
            ),
          ),
      ],
    ),
  );
}
