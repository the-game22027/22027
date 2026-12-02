import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// In place of the answer bar while you are locked out (`HexLocked`): the lockout running down
/// from the server's `lockedUntil`.
class HexLockedBar extends StatelessWidget {
  const HexLockedBar({
    required this.secondsLeft,
    required this.share,
    required this.rivalName,
    super.key,
  });

  final int secondsLeft;

  /// 0..1 of the lockout still to go.
  final double share;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(
          20,
          14,
          20,
          MatchSpacing.bottomSafeGap + MediaQuery.paddingOf(context).bottom / 2,
        ),
        decoration: BoxDecoration(
          color: Color.lerp(
            NightMatchColors.pitchNight,
            NightMatchColors.wrong,
            0.08,
          ),
          border: const Border(
            top: BorderSide(color: NightMatchColors.wrong, width: 2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.hexLockedTitle,
                    style: context.matchText.label.copyWith(
                      fontSize: 14,
                      color: NightMatchColors.wrong,
                    ),
                  ),
                ),
                Text(
                  '00:${secondsLeft.toString().padLeft(2, '0')}',
                  style: context.matchText.digits.copyWith(
                    fontSize: 20,
                    color: NightMatchColors.wrong,
                  ),
                ),
              ],
            ),
            const SizedBox(height: MatchSpacing.small),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: share.clamp(0, 1),
                minHeight: 4,
                color: NightMatchColors.wrong,
                backgroundColor: NightMatchColors.wrong.withValues(alpha: 0.20),
              ),
            ),
            const SizedBox(height: MatchSpacing.small),
            Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NightMatchColors.raised,
                borderRadius: BorderRadius.circular(MatchRadius.medium),
                border: Border.all(
                  color: NightMatchColors.wrong.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                l10n.hexLockedNote(secondsLeft, rivalName),
                style: context.matchText.caption.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
