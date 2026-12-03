import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The race at the top of `ThreadPlay`: one stop per room and a flag for the end, "أنت" over
/// your stop and the rival's name under theirs, and the thread's clock on the server's time.
class ThreadRaceStrip extends StatelessWidget {
  const ThreadRaceStrip({
    required this.roomCount,
    required this.myRoom,
    required this.rivalRoom,
    required this.rivalName,
    required this.deadline,
    super.key,
  });

  final int roomCount;
  final int myRoom;
  final int rivalRoom;
  final String rivalName;
  final DateTime deadline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String place(int room) =>
        room >= roomCount ? l10n.threadEndFlag : l10n.threadRoomName(room + 1);
    return Semantics(
      label: l10n.threadRaceSummary(place(myRoom), rivalName, place(rivalRoom)),
      child: Container(
        height: 78,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: NightMatchColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const PositionedDirectional(
                    start: 12,
                    end: 12,
                    child: Divider(
                      height: 2,
                      thickness: 2,
                      color: NightMatchColors.faintLine,
                    ),
                  ),
                  ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var stop = 0; stop <= roomCount; stop++)
                          _RaceStop(
                            stop: stop,
                            isEnd: stop == roomCount,
                            myRoom: myRoom,
                            isRivalHere: rivalRoom == stop,
                            rivalName: rivalName,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 52,
              child: ServerClockTicker(
                builder: (context, serverNow) {
                  final seconds = countSecondsLeft(deadline, serverNow);
                  return Text(
                    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: context.matchText.digits.copyWith(
                      color: seconds <= 20
                          ? NightMatchColors.wrong
                          : NightMatchColors.ink,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RaceStop extends StatelessWidget {
  const _RaceStop({
    required this.stop,
    required this.isEnd,
    required this.myRoom,
    required this.isRivalHere,
    required this.rivalName,
  });

  final int stop;
  final bool isEnd;
  final int myRoom;
  final bool isRivalHere;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final isPassed = myRoom > stop;
    final isHere = myRoom == stop;
    final tagStyle = context.matchText.caption.copyWith(
      fontSize: 9.5,
      fontWeight: FontWeight.w600,
    );
    final ink = isPassed
        ? NightMatchColors.onAccent
        : isHere
        ? NightMatchColors.ink
        : NightMatchColors.muted;
    return SizedBox(
      width: 28,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: isHere ? 1 : 0,
            child: Text(
              AppLocalizations.of(context).battleYou,
              style: tagStyle.copyWith(color: NightMatchColors.accent),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPassed
                  ? NightMatchColors.accent
                  : NightMatchColors.raised,
              border: Border.all(
                color: isHere
                    ? NightMatchColors.ink
                    : isPassed
                    ? NightMatchColors.accent
                    : NightMatchColors.line,
                width: isHere || isPassed ? 1.5 : 1,
              ),
            ),
            child: isEnd
                ? AppIcon(AppIcons.flag, size: 12, color: ink)
                : Text(
                    '${stop + 1}',
                    style: context.matchText.digits.copyWith(
                      fontSize: 12,
                      color: ink,
                    ),
                  ),
          ),
          const SizedBox(height: 3),
          Opacity(
            opacity: isRivalHere ? 1 : 0,
            child: Text(
              rivalName,
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: tagStyle.copyWith(color: NightMatchColors.rival),
            ),
          ),
        ],
      ),
    );
  }
}
