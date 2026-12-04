import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

enum MeenBannerTone { neutral, good, bad }

/// Top status bar of `MeenPlay` with optional next-flip countdown and host end control.
class MeenStatusBanner extends StatelessWidget {
  const MeenStatusBanner({
    required this.text,
    required this.tone,
    this.nextFlipAt,
    this.isHost = false,
    this.onEndMatch,
    super.key,
  });

  final String text;
  final MeenBannerTone tone;
  final DateTime? nextFlipAt;
  final bool isHost;
  final VoidCallback? onEndMatch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (bg, border, fg) = switch (tone) {
      MeenBannerTone.neutral => (
        NightMatchColors.card,
        NightMatchColors.faintLine,
        NightMatchColors.ink,
      ),
      MeenBannerTone.good => (
        NightMatchColors.right.withValues(alpha: 0.08),
        NightMatchColors.right.withValues(alpha: 0.6),
        NightMatchColors.right,
      ),
      MeenBannerTone.bad => (
        NightMatchColors.wrong.withValues(alpha: 0.08),
        NightMatchColors.wrong.withValues(alpha: 0.6),
        NightMatchColors.wrong,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(MatchSpacing.medium),
          border: Border.all(
            color: border,
            width: tone == MeenBannerTone.neutral ? 1 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  color: fg,
                ),
              ),
            ),
            if (nextFlipAt != null) ...[
              const SizedBox(width: MatchSpacing.small),
              ServerClockTicker(
                builder: (context, now) {
                  final sec = countSecondsLeft(nextFlipAt!, now);
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.whoHoldsPlayNextFlip,
                        style: context.matchText.caption.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$sec',
                        style: context.matchText.digits.copyWith(fontSize: 14),
                      ),
                    ],
                  );
                },
              ),
            ],
            if (isHost && onEndMatch != null) ...[
              const SizedBox(width: MatchSpacing.small),
              InkWell(
                key: const Key('who-holds-end-room'),
                onTap: onEndMatch,
                borderRadius: BorderRadius.circular(MatchRadius.pill),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                    border: Border.all(color: NightMatchColors.line),
                  ),
                  child: Text(
                    l10n.whoHoldsPlayEndRoomButton,
                    style: context.matchText.caption.copyWith(
                      fontSize: 11,
                      color: NightMatchColors.wrong,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
