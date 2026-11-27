import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';

/// A single friend row on `SquadScreen` (`Squad.dc.html`).
class SquadFriendRow extends StatelessWidget {
  const SquadFriendRow({required this.user, required this.onTap, super.key});

  final PublicUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final username = user.username?.trim() ?? '';

    return SolidCard(
      padding: EdgeInsets.zero,
      radius: MatchRadius.medium,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        child: InkWell(
          key: Key('squad-friend-${user.id}'),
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
                  initials: initialsForDisplayName(
                    user.displayName,
                    isRtl: isRtl,
                  ),
                  size: 38,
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
                const Icon(Icons.chevron_right, color: NightMatchColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tappable "Friend requests" banner row with optional amber count badge (`Squad.dc.html`).
class SquadRequestsRow extends StatelessWidget {
  const SquadRequestsRow({
    required this.label,
    required this.incomingCount,
    required this.onTap,
    super.key,
  });

  final String label;
  final int incomingCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SolidCard(
    padding: EdgeInsets.zero,
    radius: MatchRadius.medium,
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      child: InkWell(
        key: const Key('squad-open-requests'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium + 2,
              vertical: MatchSpacing.medium,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: context.matchText.label.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (incomingCount > 0)
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 24,
                      minHeight: 24,
                    ),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: MatchSpacing.small,
                    ),
                    decoration: BoxDecoration(
                      color: NightMatchColors.amber,
                      borderRadius: BorderRadius.circular(MatchRadius.pill),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$incomingCount',
                      style: context.matchText.digits.copyWith(
                        fontSize: 13,
                        color: NightMatchColors.onAmber,
                      ),
                    ),
                  )
                else
                  const Icon(
                    Icons.chevron_right,
                    color: NightMatchColors.muted,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
