import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Display data for a pending room invite shown on `SquadScreen` (`SquadNext.dc.html`).
/// Passed in from outside until room invites are promoted to `core/`.
class SquadRoomInvite {
  const SquadRoomInvite({required this.hostDisplayName, required this.summary});

  final String hostDisplayName;
  final String summary;
}

/// Pending room invite banner (`SquadNext.dc.html`: "فاتح أوضة · ادخل").
class SquadRoomInviteBanner extends StatelessWidget {
  const SquadRoomInviteBanner({
    required this.invite,
    required this.onJoin,
    this.onDismiss,
    super.key,
  });

  final SquadRoomInvite invite;
  final VoidCallback? onJoin;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      key: const Key('squad-room-invite-banner'),
      padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.accent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: NightMatchColors.accent.withValues(alpha: 0.14),
            blurRadius: 24,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: NightMatchColors.raisedHigh,
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.accent, width: 2),
            ),
            padding: const EdgeInsets.all(4),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                initialsForDisplayName(invite.hostDisplayName, isRtl: isRtl),
                style: context.matchText.label.copyWith(
                  color: NightMatchColors.accent,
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
                  l10n.squadInviteTitle(invite.hostDisplayName),
                  style: context.matchText.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _isolateLatinTokens(invite.summary),
                  style: context.matchText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Material(
            color: NightMatchColors.accent,
            borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
            child: PressableSurface(
              key: const Key('squad-invite-join'),
              onTap: onJoin,
              borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.large,
                  ),
                  child: Center(
                    child: Text(
                      l10n.squadInviteJoinButton,
                      style: context.matchText.label.copyWith(
                        color: NightMatchColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (onDismiss != null) ...[
            const SizedBox(width: MatchSpacing.small),
            Material(
              color: NightMatchColors.raised,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
                side: const BorderSide(color: NightMatchColors.line),
              ),
              child: IconButton(
                key: const Key('squad-invite-dismiss'),
                tooltip: l10n.squadInviteDismissTooltip,
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                padding: EdgeInsets.zero,
                icon: const AppIcon(
                  AppIcons.close,
                  size: 16,
                  color: NightMatchColors.muted,
                ),
                onPressed: onDismiss,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final _latinTokenPattern = RegExp(r'[A-Za-z][A-Za-z0-9._-]*');

/// Wraps Latin tokens (e.g. "SUS") in Unicode First-Strong Isolate marks so they stay ordered in RTL.
String _isolateLatinTokens(String text) =>
    text.replaceAllMapped(_latinTokenPattern, (m) => '\u2068${m[0]}\u2069');
