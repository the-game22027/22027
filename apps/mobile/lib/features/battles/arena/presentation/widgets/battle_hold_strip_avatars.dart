import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_avatar.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_hold_scope.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The players still in the battle, as overlapping avatars on the hold strip. A big room shows
/// the first few and «+N» for the rest, so the line and «نكمل» keep their room on a small phone.
class BattleHoldAvatars extends StatelessWidget {
  const BattleHoldAvatars({
    required this.battle,
    required this.hold,
    super.key,
  });

  final BattleState battle;
  final BattleHold hold;

  static const _overlap = MatchSpacing.small;
  static const _mostCircles = 4;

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
    final faces = players.length > _mostCircles
        ? players.take(_mostCircles - 1).toList()
        : players;
    final others = players.skip(faces.length).toList();
    final circleCount = faces.length + (others.isEmpty ? 0 : 1);
    return SizedBox(
      width: size + stride * (circleCount - 1),
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = 0; index < faces.length; index++)
            PositionedDirectional(
              start: stride * index,
              child: BattleHoldAvatar(
                player: faces[index],
                isReady: hold.readyParticipantIds.contains(
                  faces[index].participantId,
                ),
                label: _labelOf(l10n, faces[index]),
              ),
            ),
          if (others.isNotEmpty)
            PositionedDirectional(
              start: stride * faces.length,
              child: _OtherPlayersCount(
                count: others.length,
                label: [
                  for (final player in others) _labelOf(l10n, player),
                ].join('\n'),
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

/// «+N» for the players who do not fit; a screen reader hears each one's state.
class _OtherPlayersCount extends StatelessWidget {
  const _OtherPlayersCount({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: Container(
        width: BattleHoldStripMetrics.avatarSize,
        height: BattleHoldStripMetrics.avatarSize,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: NightMatchColors.raisedHigh,
          shape: BoxShape.circle,
        ),
        child: Text(
          '+$count',
          textDirection: TextDirection.ltr,
          style: context.matchText.caption.copyWith(
            color: NightMatchColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
