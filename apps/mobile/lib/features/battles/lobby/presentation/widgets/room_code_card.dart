import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The room's code, big, with the two ways to bring friends in (artboard `RoomLobby`).
class RoomCodeCard extends StatelessWidget {
  const RoomCodeCard({
    required this.code,
    required this.onShareLink,
    required this.onInviteFriends,
    super.key,
  });

  final String code;
  final VoidCallback onShareLink;
  final VoidCallback onInviteFriends;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hintStyle = context.matchText.caption.copyWith(
      color: NightMatchColors.muted,
    );
    return SolidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.roomCodeLabel, style: hintStyle),
              Flexible(child: Text(l10n.roomCodeExpiryHint, style: hintStyle)),
            ],
          ),
          const SizedBox(height: MatchSpacing.medium),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              code,
              textAlign: TextAlign.center,
              style: context.matchText.digits.copyWith(
                fontSize: 40,
                letterSpacing: 6,
              ),
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          Row(
            children: [
              Expanded(
                child: AccentButton(
                  label: l10n.roomShareLinkButton,
                  icon: AppIcons.share,
                  onPressed: onShareLink,
                ),
              ),
              const SizedBox(width: MatchSpacing.small),
              Expanded(
                child: SecondaryButton(
                  label: l10n.roomInviteFriendsButton,
                  icon: AppIcons.userPlus,
                  onPressed: onInviteFriends,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
