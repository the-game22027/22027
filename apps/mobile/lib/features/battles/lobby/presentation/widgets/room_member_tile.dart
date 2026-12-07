import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One player of the lobby (artboard `RoomLobby`): accent edge for me, a badge for the host, and
/// a remove button when the host looks at someone else.
class RoomMemberTile extends StatelessWidget {
  const RoomMemberTile({
    required this.name,
    required this.isMe,
    required this.isHost,
    this.avatarUrl,
    this.onRemove,
    super.key,
  });

  final String name;
  final String? avatarUrl;
  final bool isMe;
  final bool isHost;

  /// Null unless the viewer is the host and this is another player.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: isMe ? NightMatchColors.accent : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: 10,
        ),
        child: Row(
          children: [
            PlayerAvatar(
              initials: findInitialsOfName(name),
              avatarUrl: avatarUrl,
              size: 36,
              isMe: isMe,
            ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: Text(
                isMe ? '$name (${l10n.battleYou})' : name,
                style: context.matchText.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isHost)
              Pill(
                label: l10n.roomHostBadge,
                color: NightMatchColors.accent,
                background: NightMatchColors.accent.withValues(alpha: 0.14),
              ),
            if (onRemove != null)
              IconButton(
                tooltip: l10n.roomRemoveMemberLabel(name),
                icon: const AppIcon(AppIcons.close, size: 18),
                color: NightMatchColors.muted,
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}
