import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/presentation/widgets/network_states.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Incoming friend request card on the Network tab (`Network.dc.html`).
class NetworkIncomingCard extends StatelessWidget {
  const NetworkIncomingCard({
    required this.request,
    required this.isBusy,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onDecline,
    super.key,
  });

  final FriendRequest request;
  final bool isBusy;
  final VoidCallback onOpenProfile;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final localeCode = Localizations.localeOf(context).languageCode;
    final username = request.from.username?.trim() ?? '';
    final subtitle = username.isNotEmpty
        ? '@$username'
        : formatNetworkDate(request.createdAt, localeCode);

    return Container(
      key: Key('network-incoming-${request.id}'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
        border: Border.all(
          color: NightMatchColors.chalk.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: PressableSurface(
              key: Key('network-incoming-profile-${request.from.id}'),
              onTap: onOpenProfile,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: NightMatchColors.raised,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: NightMatchColors.rival,
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.all(4),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        initialsForDisplayName(
                          request.from.displayName,
                          isRtl: isRtl,
                        ),
                        style: context.matchText.label.copyWith(
                          fontSize: 15,
                          color: NightMatchColors.rival,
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
          ),
          const SizedBox(width: MatchSpacing.medium),
          Material(
            color: NightMatchColors.accent,
            borderRadius: BorderRadius.circular(MatchRadius.small + 2),
            child: PressableSurface(
              key: Key('network-accept-${request.id}'),
              onTap: isBusy ? null : onAccept,
              borderRadius: BorderRadius.circular(MatchRadius.small + 2),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                  ),
                  child: Center(
                    child: Text(
                      l10n.networkAcceptButton,
                      style: context.matchText.label.copyWith(
                        color: NightMatchColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.medium),
          Material(
            color: NightMatchColors.raised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.small + 2),
              side: const BorderSide(color: NightMatchColors.line),
            ),
            child: IconButton(
              key: Key('network-decline-${request.id}'),
              tooltip: l10n.friendsDeclineTooltip(request.from.displayName),
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              icon: const AppIcon(
                AppIcons.close,
                size: 16,
                color: NightMatchColors.muted,
              ),
              onPressed: isBusy ? null : onDecline,
            ),
          ),
        ],
      ),
    );
  }
}
