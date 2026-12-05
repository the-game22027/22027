import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Trailing controls on [NetworkIncomingCard]: "قبول" + decline while pending, or
/// outlined "العب معاه" after the request is accepted (`NetworkNext.dc.html`).
class NetworkIncomingActions extends StatelessWidget {
  const NetworkIncomingActions({
    required this.requestId,
    required this.senderId,
    required this.senderName,
    required this.isBusy,
    required this.isAccepted,
    required this.onAccept,
    required this.onDecline,
    required this.onPlayWith,
    super.key,
  });

  final String requestId;
  final String senderId;
  final String senderName;
  final bool isBusy;
  final bool isAccepted;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback? onPlayWith;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (isAccepted) {
      return Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          side: BorderSide(
            color: NightMatchColors.accent.withValues(alpha: 0.55),
          ),
        ),
        child: PressableSurface(
          key: Key('network-play-with-$senderId'),
          onTap: onPlayWith,
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  l10n.networkPlayWithAcceptedButton,
                  style: context.matchText.label.copyWith(
                    fontSize: 13,
                    color: NightMatchColors.accent,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: NightMatchColors.accent,
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          child: PressableSurface(
            key: Key('network-accept-$requestId'),
            onTap: isBusy ? null : onAccept,
            borderRadius: BorderRadius.circular(MatchRadius.small + 2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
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
        const SizedBox(width: MatchSpacing.small),
        Material(
          color: NightMatchColors.raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MatchRadius.small + 2),
            side: const BorderSide(color: NightMatchColors.line),
          ),
          child: IconButton(
            key: Key('network-decline-$requestId'),
            tooltip: l10n.friendsDeclineTooltip(senderName),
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
    );
  }
}
