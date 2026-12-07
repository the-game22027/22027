import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One friend in the invite sheet (artboard `RoomInviteSheet`): a tick box, and after sending,
/// what the server answered for them.
class InviteFriendRow extends StatelessWidget {
  const InviteFriendRow({
    required this.name,
    required this.isPicked,
    required this.onTap,
    this.avatarUrl,
    this.result,
    super.key,
  });

  final String name;
  final String? avatarUrl;
  final bool isPicked;
  final InviteResult? result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = this.result;
    final note = result == null
        // Online status comes with P8e; until then every invite waits for the app to open.
        ? l10n.roomInviteFindsItLater
        : switch (result) {
            InviteResult.invited => l10n.roomInviteResultInvited,
            InviteResult.alreadyInvited => l10n.roomInviteResultAlreadyInvited,
            InviteResult.alreadyMember => l10n.roomInviteResultAlreadyMember,
            InviteResult.notAvailable => l10n.roomInviteResultNotAvailable,
          };
    final noteColor = switch (result) {
      InviteResult.invited ||
      InviteResult.alreadyInvited => NightMatchColors.right,
      InviteResult.alreadyMember => NightMatchColors.right,
      InviteResult.notAvailable => NightMatchColors.wrong,
      null => NightMatchColors.muted,
    };
    return Semantics(
      button: true,
      checked: isPicked,
      child: Material(
        color: NightMatchColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          side: BorderSide(
            color: isPicked ? NightMatchColors.accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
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
                ),
                const SizedBox(width: MatchSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: context.matchText.label),
                      Text(
                        note,
                        style: context.matchText.caption.copyWith(
                          color: noteColor,
                        ),
                      ),
                    ],
                  ),
                ),
                _TickBox(isPicked: isPicked),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TickBox extends StatelessWidget {
  const _TickBox({required this.isPicked});

  final bool isPicked;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      color: isPicked ? NightMatchColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(
        color: isPicked ? NightMatchColors.accent : NightMatchColors.disabled,
        width: 2,
      ),
    ),
    child: isPicked
        ? const AppIcon(
            AppIcons.check,
            size: 16,
            color: NightMatchColors.onAccent,
          )
        : null,
  );
}
