import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/presentation/widgets/network_states.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Outgoing friend request card on the Network tab (`Network.dc.html`).
class NetworkOutgoingCard extends StatelessWidget {
  const NetworkOutgoingCard({
    required this.request,
    required this.isBusy,
    required this.onOpenProfile,
    required this.onCancel,
    super.key,
  });

  final FriendRequest request;
  final bool isBusy;
  final VoidCallback onOpenProfile;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final localeCode = Localizations.localeOf(context).languageCode;
    final username = request.to.username?.trim() ?? '';
    final subtitle = username.isNotEmpty
        ? '@$username'
        : formatNetworkDate(request.createdAt, localeCode);

    return PressableBox(
      onTap: onOpenProfile,
      key: Key('network-outgoing-${request.id}'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              key: Key('network-outgoing-profile-${request.to.id}'),
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: NightMatchColors.raised,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: AvatarPhoto(
                    url: request.to.avatarUrl,
                    size: 40,
                    fallback: Padding(
                      padding: const EdgeInsets.all(4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          initialsForDisplayName(
                            request.to.displayName,
                            isRtl: isRtl,
                          ),
                          style: context.matchText.label.copyWith(
                            color: NightMatchColors.muted,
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
                        request.to.displayName,
                        style: context.matchText.label.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (username.isNotEmpty)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            subtitle,
                            style: context.matchText.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      else
                        Text(
                          subtitle,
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
          PressableSurface(
            key: Key('network-cancel-${request.id}'),
            onTap: isBusy ? null : onCancel,
            borderRadius: BorderRadius.circular(MatchRadius.small),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MatchSpacing.medium,
                ),
                child: Center(
                  child: Text(
                    l10n.networkCancelButton,
                    style: context.matchText.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: NightMatchColors.muted,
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
