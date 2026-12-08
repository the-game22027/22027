import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';

/// One player on the final scoreboard: the photo in a ring that lights in his colour when he won,
/// and his name under it.
class BattleEndSide extends StatelessWidget {
  const BattleEndSide({
    super.key,
    required this.player,
    required this.label,
    required this.isMe,
    required this.isWinner,
  });

  final BattlePlayer? player;
  final String label;
  final bool isMe;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final color = isMe ? NightMatchColors.accent : NightMatchColors.rival;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isWinner ? color : NightMatchColors.faintLine,
              width: 2.5,
            ),
            boxShadow: isWinner
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: .35),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: PlayerAvatar(
            initials: findInitialsOfName(player?.displayName ?? label),
            avatarUrl: player?.avatarUrl,
            size: 58,
            isMe: isMe,
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: context.matchText.label.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isWinner ? NightMatchColors.ink : NightMatchColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}
