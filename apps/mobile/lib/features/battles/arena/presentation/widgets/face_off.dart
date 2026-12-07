import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Me in accent against the opponent in orange, big (artboard `MatchFound`). A bot says so.
class FaceOff extends StatelessWidget {
  const FaceOff({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = findMyPlayer(battle);
    final rival = findRivalPlayer(battle);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Player(
          initials: findInitialsOfName(me?.displayName ?? ''),
          avatarUrl: me?.avatarUrl,
          name: l10n.battleYou,
          color: NightMatchColors.accent,
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 22),
          child: Text(
            'VS',
            style: context.matchText.digits.copyWith(
              fontSize: 36,
              color: NightMatchColors.muted,
            ),
          ),
        ),
        _Player(
          initials: findInitialsOfName(rival?.displayName ?? ''),
          avatarUrl: rival?.avatarUrl,
          name: rival?.displayName ?? '',
          color: NightMatchColors.rival,
          badge: rival?.kind == BattlePlayerKind.bot
              ? l10n.battleBotBadge
              : null,
        ),
      ],
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({
    required this.initials,
    required this.name,
    required this.color,
    this.avatarUrl,
    this.badge,
  });

  final String initials;
  final String? avatarUrl;
  final String name;
  final Color color;
  final String? badge;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 130,
    child: Column(
      children: [
        Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: NightMatchColors.raisedHigh,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
          ),
          child: AvatarPhoto(
            url: avatarUrl,
            size: 78,
            fallback: Text(
              initials,
              style: context.matchText.title.copyWith(color: color),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: context.matchText.label.copyWith(fontSize: 17),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (badge != null)
          Text(
            badge!,
            style: context.matchText.caption.copyWith(
              color: NightMatchColors.rival,
            ),
          ),
      ],
    ),
  );
}
