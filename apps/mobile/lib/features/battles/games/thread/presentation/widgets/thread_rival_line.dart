import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The rival in `ThreadPlay`: only their room and their lockouts, never their question or
/// what they typed (`08` §17.2).
class ThreadRivalLine extends StatelessWidget {
  const ThreadRivalLine({
    required this.rivalName,
    required this.rivalRoom,
    required this.roomCount,
    required this.lockSecondsLeft,
    required this.wrongAnswers,
    super.key,
  });

  final String rivalName;
  final int rivalRoom;
  final int roomCount;
  final int lockSecondsLeft;
  final int wrongAnswers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLocked = lockSecondsLeft > 0;
    final state = isLocked
        ? l10n.threadLockedPill(lockSecondsLeft)
        : wrongAnswers == 0
        ? l10n.threadRivalNoMistakes
        : l10n.threadRivalMistakes(wrongAnswers);
    final place = rivalRoom >= roomCount
        ? l10n.threadEndFlag
        : l10n.threadRoomName(rivalRoom + 1);
    final style = context.matchText.caption.copyWith(fontSize: 12.5);
    return Semantics(
      liveRegion: true,
      child: Container(
        height: 40,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          border: Border.all(
            color: NightMatchColors.rival.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: NightMatchColors.rival,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${l10n.threadRivalIn(rivalName)} '),
                    TextSpan(
                      text: place,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: NightMatchColors.rival,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(color: NightMatchColors.ink),
              ),
            ),
            Text(
              state,
              style: style.copyWith(
                fontSize: 11.5,
                color: isLocked
                    ? NightMatchColors.wrong
                    : NightMatchColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
