import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Incoming friend request row with Accept and Decline buttons (`FriendRequests.dc.html`).
class IncomingFriendRequestRow extends StatelessWidget {
  const IncomingFriendRequestRow({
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
    final sentDate = _toWesternDigits(
      DateFormat.yMMMd(localeCode).format(request.createdAt.toLocal()),
    );

    return SolidCard(
      key: Key('incoming-request-${request.id}'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      radius: MatchRadius.medium,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onOpenProfile,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: Row(
                children: [
                  PlayerAvatar(
                    initials: initialsForDisplayName(
                      request.from.displayName,
                      isRtl: isRtl,
                    ),
                    size: 38,
                  ),
                  const SizedBox(width: MatchSpacing.small + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.from.displayName,
                          style: context.matchText.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(sentDate, style: context.matchText.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Material(
            color: NightMatchColors.accent,
            borderRadius: BorderRadius.circular(MatchRadius.small),
            child: InkWell(
              key: Key('accept-request-${request.id}'),
              onTap: isBusy ? null : onAccept,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.medium + 2,
                  ),
                  child: Center(
                    child: Text(
                      l10n.friendsAcceptButton,
                      style: context.matchText.label.copyWith(
                        fontSize: 13,
                        color: NightMatchColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Material(
            color: NightMatchColors.raised,
            borderRadius: BorderRadius.circular(MatchRadius.small),
            child: IconButton(
              key: Key('decline-request-${request.id}'),
              tooltip: l10n.friendsDeclineTooltip(request.from.displayName),
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.close,
                size: 18,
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

String _toWesternDigits(String text) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final codeUnit in text.codeUnits) {
    final index = arabicIndic.indexOf(String.fromCharCode(codeUnit));
    buffer.write(index == -1 ? String.fromCharCode(codeUnit) : '$index');
  }
  return buffer.toString();
}
