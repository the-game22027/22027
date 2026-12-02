import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_reveal.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_reveal_room_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One pill per thread in `ThreadResult`: "الخيط 1" and who took it; the chosen one in accent.
class ThreadResultTabs extends StatelessWidget {
  const ThreadResultTabs({
    required this.reveals,
    required this.shown,
    required this.youId,
    required this.rivalName,
    required this.onPick,
    super.key,
  });

  final List<ThreadReveal> reveals;
  final int shown;
  final String youId;
  final String rivalName;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final (index, reveal) in reveals.indexed) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(
            child: Material(
              color: index == shown
                  ? NightMatchColors.accent
                  : NightMatchColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MatchRadius.pill),
                side: const BorderSide(color: NightMatchColors.line),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => onPick(index),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: MatchSizes.touchTarget,
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: index == shown
                          ? NightMatchColors.onAccent
                          : NightMatchColors.ink,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.threadTabTitle(reveal.roundNo),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          reveal.winnerIds.contains(youId)
                              ? l10n.threadTabYours
                              : reveal.winnerIds.isEmpty
                              ? l10n.threadDraw
                              : l10n.threadTabRivals(rivalName),
                          style: const TextStyle(fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The chosen thread in `ThreadResult`: how it ended, then each room with a tag for you
/// ("أنت", "قفزتها" or "موصلتش") and one for the rival.
class ThreadResultRooms extends StatelessWidget {
  const ThreadResultRooms({
    required this.reveal,
    required this.summary,
    required this.youId,
    required this.rivalId,
    required this.rivalName,
    this.jumpedFromRoom,
    super.key,
  });

  final ThreadReveal reveal;
  final String summary;
  final String youId;
  final String rivalId;
  final String rivalName;
  final int? jumpedFromRoom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myRoom = reveal.findRoomReachedBy(youId);
    final rivalRoom = reveal.findRoomReachedBy(rivalId);
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            summary,
            style: context.matchText.label.copyWith(
              fontSize: 13,
              color: NightMatchColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          for (final room in reveal.rooms) ...[
            ThreadRevealRoomTile(
              room: room,
              isReachedByYou: myRoom > room.room,
              isLit: false,
              trailing: Column(
                children: [
                  _myTag(l10n, room.room, myRoom),
                  const SizedBox(height: 3),
                  rivalRoom > room.room
                      ? ThreadRoomTag(
                          label: rivalName,
                          background: NightMatchColors.rival,
                          color: NightMatchColors.pitchNight,
                        )
                      : ThreadRoomTag(
                          label: l10n.threadTagRivalMissed,
                          background: NightMatchColors.chalk.withValues(
                            alpha: 0.06,
                          ),
                          color: NightMatchColors.muted,
                        ),
                ],
              ),
            ),
            const SizedBox(height: 5),
          ],
        ],
      ),
    );
  }

  Widget _myTag(AppLocalizations l10n, int room, int myRoom) {
    if (room == jumpedFromRoom) {
      return ThreadRoomTag(
        label: l10n.threadJumpedTag,
        background: NightMatchColors.accent.withValues(alpha: 0.12),
        color: NightMatchColors.accent,
        borderColor: NightMatchColors.accent.withValues(alpha: 0.7),
      );
    }
    return myRoom > room
        ? ThreadRoomTag(
            label: l10n.threadTagReached,
            background: NightMatchColors.accent,
            color: NightMatchColors.onAccent,
            borderColor: NightMatchColors.accent,
          )
        : ThreadRoomTag(
            label: l10n.threadTagYouMissed,
            background: NightMatchColors.card.withValues(alpha: 0),
            color: NightMatchColors.muted,
            borderColor: NightMatchColors.line,
          );
  }
}
