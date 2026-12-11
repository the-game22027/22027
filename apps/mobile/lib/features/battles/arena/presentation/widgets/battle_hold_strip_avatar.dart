import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_hold_scope.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';

/// One player on the hold strip: a grey ring while waiting, a green tick once ready.
class BattleHoldAvatar extends StatelessWidget {
  const BattleHoldAvatar({
    required this.player,
    required this.isReady,
    required this.label,
    super.key,
  });

  final BattlePlayer player;
  final bool isReady;
  final String label;

  @override
  Widget build(BuildContext context) {
    const size = BattleHoldStripMetrics.avatarSize;
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _AvatarFace(player: player, isReady: isReady, size: size),
              if (isReady)
                const PositionedDirectional(
                  bottom: -2,
                  end: -2,
                  child: _ReadyBadge(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarFace extends StatelessWidget {
  const _AvatarFace({
    required this.player,
    required this.isReady,
    required this.size,
  });

  final BattlePlayer player;
  final bool isReady;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: isReady
          ? null
          : Border.all(color: NightMatchColors.muted, width: 1.5),
    ),
    child: Padding(
      padding: EdgeInsets.all(isReady ? 0 : 1.5),
      child: PlayerAvatar(
        initials: findInitialsOfName(player.displayName),
        avatarUrl: player.avatarUrl,
        size: isReady ? size : size - 3,
      ),
    ),
  );
}

class _ReadyBadge extends StatelessWidget {
  const _ReadyBadge();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.accent,
      shape: BoxShape.circle,
      border: Border.fromBorderSide(
        BorderSide(color: NightMatchColors.card, width: 1.5),
      ),
    ),
    child: SizedBox.square(
      dimension: 14,
      child: Center(
        child: AppIcon(
          AppIcons.tick,
          size: 9,
          color: NightMatchColors.onAccent,
        ),
      ),
    ),
  );
}
