import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_hold_scope.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The players still in the battle, as overlapping avatars on the hold strip.
class BattleHoldAvatars extends StatelessWidget {
  const BattleHoldAvatars({
    required this.battle,
    required this.hold,
    super.key,
  });

  final BattleState battle;
  final BattleHold hold;

  static const _overlap = MatchSpacing.small;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final players = [
      for (final player in battle.players)
        if (!player.hasForfeited) player,
    ];
    if (players.isEmpty) return const SizedBox.shrink();
    const size = BattleHoldStripMetrics.avatarSize;
    final stride = size - _overlap;
    return SizedBox(
      width: size + stride * (players.length - 1),
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = 0; index < players.length; index++)
            PositionedDirectional(
              start: stride * index,
              child: _HoldAvatar(
                player: players[index],
                isReady: hold.readyParticipantIds.contains(
                  players[index].participantId,
                ),
                label: _labelOf(l10n, players[index]),
              ),
            ),
        ],
      ),
    );
  }

  String _labelOf(AppLocalizations l10n, BattlePlayer player) {
    final ready = hold.readyParticipantIds.contains(player.participantId);
    final name = player.displayName;
    return ready
        ? l10n.battleHoldPlayerReadyLabel(name)
        : l10n.battleHoldPlayerNotReadyLabel(name);
  }
}

class _HoldAvatar extends StatelessWidget {
  const _HoldAvatar({
    required this.player,
    required this.isReady,
    required this.label,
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
