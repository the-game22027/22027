import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Every player still in the battle, with a tick once he said «نكمل».
class BattleHoldPlayers extends StatelessWidget {
  const BattleHoldPlayers({
    required this.battle,
    required this.hold,
    super.key,
  });

  final BattleState battle;
  final BattleHold hold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final player in battle.players)
          if (!player.hasForfeited)
            _PlayerChip(
              name: player.participantId == battle.youParticipantId
                  ? l10n.battleYou
                  : player.displayName,
              initials: findInitialsOfName(player.displayName),
              avatarUrl: player.avatarUrl,
              isReady: hold.readyParticipantIds.contains(player.participantId),
              status: hold.readyParticipantIds.contains(player.participantId)
                  ? l10n.battleHoldReady
                  : l10n.battleHoldNotReady,
            ),
      ],
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.name,
    required this.initials,
    required this.avatarUrl,
    required this.isReady,
    required this.status,
  });

  final String name;
  final String initials;
  final String? avatarUrl;
  final bool isReady;
  final String status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      color: isReady
          ? NightMatchColors.accent.withValues(alpha: .14)
          : NightMatchColors.chalk.withValues(alpha: .06),
      border: Border.all(
        color: isReady ? NightMatchColors.accent : NightMatchColors.faintLine,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerAvatar(initials: initials, avatarUrl: avatarUrl, size: 30),
        const SizedBox(width: 8),
        Text(
          name,
          style: context.matchText.label.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 6),
        if (isReady)
          const AppIcon(AppIcons.tick, size: 14, color: NightMatchColors.accent)
        else
          Text(
            status,
            style: context.matchText.caption.copyWith(fontSize: 11.5),
          ),
      ],
    ),
  );
}
