import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A single friend row on `SquadScreen` (`Squad.dc.html`), with optional online dot and
/// "العب معاه" action callback wired from outside.
class SquadFriendRow extends StatelessWidget {
  const SquadFriendRow({
    required this.user,
    required this.onTap,
    this.isOnline = false,
    this.onPlayWith,
    super.key,
  });

  final PublicUser user;
  final VoidCallback onTap;
  final bool isOnline;
  final VoidCallback? onPlayWith;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final username = user.username?.trim() ?? '';

    return SolidCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      radius: MatchRadius.medium,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: Key('squad-friend-${user.id}'),
              onTap: onTap,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: Row(
                children: [
                  PlayerAvatar(
                    initials: initialsForDisplayName(
                      user.displayName,
                      isRtl: isRtl,
                    ),
                    size: 38,
                    isOnline: isOnline,
                  ),
                  const SizedBox(width: MatchSpacing.medium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          style: context.matchText.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (username.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '@$username',
                              style: context.matchText.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.small),
              side: BorderSide(
                color: NightMatchColors.accent.withValues(alpha: 0.5),
              ),
            ),
            child: InkWell(
              key: Key('squad-play-${user.id}'),
              onTap: onPlayWith,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.medium,
                  ),
                  child: Center(
                    child: Text(
                      l10n.friendsPlayWithButton,
                      style: context.matchText.label.copyWith(
                        fontSize: 13,
                        color: NightMatchColors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
