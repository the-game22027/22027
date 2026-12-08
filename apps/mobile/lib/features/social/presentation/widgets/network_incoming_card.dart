import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/presentation/widgets/network_incoming_actions.dart';
import 'package:the_game/features/social/presentation/widgets/network_states.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Incoming friend request card on Discover (`NetworkNext.dc.html`): shows "قبول" + decline
/// while pending, then flips to green "نزل الشلة ✓" + "العب معاه" once accepted.
class NetworkIncomingCard extends StatelessWidget {
  const NetworkIncomingCard({
    required this.request,
    required this.isBusy,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onDecline,
    this.isAccepted = false,
    this.onPlayWith,
    super.key,
  });

  final FriendRequest request;
  final bool isBusy;
  final VoidCallback onOpenProfile;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final bool isAccepted;
  final VoidCallback? onPlayWith;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final localeCode = Localizations.localeOf(context).languageCode;
    final username = request.from.username?.trim() ?? '';
    final pendingSubtitle = username.isNotEmpty
        ? '@$username'
        : formatNetworkDate(request.createdAt, localeCode);
    final ringColor = isAccepted
        ? NightMatchColors.right
        : NightMatchColors.rival;
    final edgeColor = isAccepted
        ? NightMatchColors.right.withValues(alpha: 0.35)
        : NightMatchColors.chalk.withValues(alpha: 0.08);

    return PressableBox(
      onTap: onOpenProfile,
      key: Key('network-incoming-${request.id}'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
        border: Border.all(color: edgeColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              key: Key('network-incoming-profile-${request.from.id}'),
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    shape: BoxShape.circle,
                    border: Border.all(color: ringColor, width: 2),
                  ),
                  padding: const EdgeInsets.all(2),
                  alignment: Alignment.center,
                  child: AvatarPhoto(
                    url: request.from.avatarUrl,
                    size: 36,
                    fallback: Padding(
                      padding: const EdgeInsets.all(2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          initialsForDisplayName(
                            request.from.displayName,
                            isRtl: isRtl,
                          ),
                          style: context.matchText.label.copyWith(
                            fontSize: 15,
                            color: ringColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: MatchSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.from.displayName,
                        style: context.matchText.label.copyWith(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isAccepted)
                        Text(
                          l10n.networkAcceptedNote,
                          style: context.matchText.caption.copyWith(
                            color: NightMatchColors.right,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else if (username.isNotEmpty)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            pendingSubtitle,
                            style: context.matchText.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      else
                        Text(
                          pendingSubtitle,
                          style: context.matchText.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: MatchSpacing.medium),
          NetworkIncomingActions(
            requestId: request.id,
            senderId: request.from.id,
            senderName: request.from.displayName,
            isBusy: isBusy,
            isAccepted: isAccepted,
            onAccept: onAccept,
            onDecline: onDecline,
            onPlayWith: onPlayWith,
          ),
        ],
      ),
    );
  }
}
