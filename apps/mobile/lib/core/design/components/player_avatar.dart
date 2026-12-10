import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A player's circular avatar: their photo when [avatarUrl] is usable, else [initials] on a disc.
/// [isMe] colours the initials accent; [isOnline] adds the green dot of friends' online status.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    required this.initials,
    this.avatarUrl,
    this.size = MatchSizes.avatar,
    this.isMe = false,
    this.isOnline = false,
    this.cacheManager,
    super.key,
  });

  final String initials;
  final String? avatarUrl;
  final double size;
  final bool isMe;
  final bool isOnline;

  /// Optional override for tests.
  final BaseCacheManager? cacheManager;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: AvatarPhoto(
            url: avatarUrl,
            size: size,
            cacheManager: cacheManager,
            fallback: _buildInitialsDisc(context),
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

  Widget _buildInitialsDisc(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: NightMatchColors.raisedHigh,
      shape: BoxShape.circle,
    ),
    child: Padding(
      padding: EdgeInsets.all(size * 0.14),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initials,
            maxLines: 1,
            style: context.matchText.label.copyWith(
              fontSize: size * 0.36,
              height: 1.1,
              color: isMe ? NightMatchColors.accent : NightMatchColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
