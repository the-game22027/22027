import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_reveal_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Your room in `ThreadPlay`: which room (or the jump), its question as the server sent it, and
/// at the bottom the hint letter or the next lockout, with the "مقفول" pill while locked.
class ThreadRoomCard extends StatelessWidget {
  const ThreadRoomCard({
    required this.room,
    required this.roomCount,
    required this.lockSecondsLeft,
    this.nextLockSeconds,
    super.key,
  });

  final ThreadRoomView room;
  final int roomCount;

  /// 0 when you may answer.
  final int lockSecondsLeft;

  /// The lockout a wrong answer would bring, from the config; null hides the line.
  final int? nextLockSeconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLocked = lockSecondsLeft > 0;
    final letter = room.letter;
    final hop = describeThreadHop(room.hop ?? '', l10n);
    final footnote = isLocked
        ? ''
        : letter != null
        ? l10n.threadHintLetter(letter)
        : nextLockSeconds != null
        ? l10n.threadNextLock(nextLockSeconds!)
        : '';
    return Container(
      constraints: const BoxConstraints(minHeight: 250),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: MatchSpacing.medium + 2,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: isLocked
              ? NightMatchColors.wrong.withValues(alpha: 0.7)
              : room.isJumping
              ? NightMatchColors.accent
              : NightMatchColors.line,
          width: isLocked || room.isJumping ? 1.5 : 1,
        ),
        boxShadow: room.isJumping
            ? [
                BoxShadow(
                  color: NightMatchColors.accent.withValues(alpha: 0.18),
                  blurRadius: 28,
                ),
              ]
            : null,
      ),
      // The footnote sits at the bottom of the card however short the question is.
      child: IntrinsicHeight(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    room.isJumping
                        ? l10n.threadJumpTitle(room.room + 1, room.room + 3)
                        : l10n.threadRoomTitle(room.room + 1, roomCount),
                    style: context.matchText.label.copyWith(
                      fontSize: 13,
                      color: room.isJumping
                          ? NightMatchColors.accent
                          : NightMatchColors.ink,
                    ),
                  ),
                ),
                if (hop.isNotEmpty) _HopBadge(label: hop),
              ],
            ),
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(
                room.question,
                style: context.matchText.title.copyWith(
                  fontSize: 21,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: MatchSpacing.large),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    footnote,
                    style: context.matchText.caption.copyWith(
                      color: letter != null && !isLocked
                          ? NightMatchColors.accent
                          : NightMatchColors.muted,
                    ),
                  ),
                ),
                if (isLocked) _LockedPill(seconds: lockSecondsLeft),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LockedPill extends StatelessWidget {
  const _LockedPill({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.wrong.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        border: Border.all(
          color: NightMatchColors.wrong.withValues(alpha: 0.55),
        ),
      ),
      child: Text(
        AppLocalizations.of(context).threadLockedPill(seconds),
        style: context.matchText.label.copyWith(
          fontSize: 12.5,
          color: NightMatchColors.wrong,
        ),
      ),
    ),
  );
}

/// What kind of link the question asks for ("أول جول", "الكابتن"), from the room's hop.
class _HopBadge extends StatelessWidget {
  const _HopBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsetsDirectional.only(start: MatchSpacing.small),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: NightMatchColors.raisedHigh,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Text(label, style: context.matchText.caption.copyWith(fontSize: 11)),
  );
}
