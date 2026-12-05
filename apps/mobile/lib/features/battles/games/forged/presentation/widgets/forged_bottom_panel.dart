import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';

/// The bottom of the forge and investigate screens while no name is picked (artboard
/// `ForgedPlay`): what this card is, the time bar, an optional notice and the phase's buttons.
class ForgedBottomPanel extends StatelessWidget {
  const ForgedBottomPanel({
    required this.message,
    required this.hint,
    required this.children,
    super.key,
    this.deadline,
    this.totalTime,
    this.notice,
  });

  final String message;
  final String hint;
  final DateTime? deadline;
  final Duration? totalTime;

  /// The lens's answer, in the accent.
  final String? notice;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final body = context.matchText.body.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.5,
    );
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.extraLarge,
        14,
        MatchSpacing.extraLarge,
        MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: NightMatchColors.card,
        border: Border(top: BorderSide(color: NightMatchColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$message '),
                TextSpan(
                  text: hint,
                  style: body.copyWith(
                    fontWeight: FontWeight.w400,
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ),
            style: body,
          ),
          if (deadline case final deadline?) ...[
            const SizedBox(height: 10),
            ServerClockTicker(
              builder: (context, serverNow) {
                final total = totalTime?.inMilliseconds ?? 0;
                final share = total <= 0
                    ? 1.0
                    : (deadline.difference(serverNow).inMilliseconds / total)
                          .clamp(0.0, 1.0);
                final isLate = countSecondsLeft(deadline, serverNow) <= 5;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 4,
                    color: isLate
                        ? NightMatchColors.wrong
                        : NightMatchColors.accent,
                    backgroundColor: NightMatchColors.faintLine,
                  ),
                );
              },
            ),
          ],
          if (notice case final notice?) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(
                notice,
                style: body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: NightMatchColors.accent,
                ),
              ),
            ),
          ],
          if (children.isNotEmpty) const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}
