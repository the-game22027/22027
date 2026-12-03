import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_reveal.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_reveal_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One revealed room (`ThreadPlay` reveal and `ThreadResult`): its number, question, answer and
/// hop. [trailing] holds the tags ("قفزتها", "أنت", the rival's name).
class ThreadRevealRoomTile extends StatelessWidget {
  const ThreadRevealRoomTile({
    required this.room,
    required this.isReachedByYou,
    this.isLit = true,
    this.trailing,
    super.key,
  });

  final ThreadRevealRoom room;
  final bool isReachedByYou;

  /// The reveal after a thread lights the rooms you passed; the segment result does not.
  final bool isLit;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLitHere = isLit && isReachedByYou;
    final hop = describeThreadHop(room.hop, l10n);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.small),
        border: isLit
            ? Border.all(
                color: isLitHere
                    ? NightMatchColors.accent.withValues(alpha: 0.35)
                    : NightMatchColors.chalk.withValues(alpha: 0.08),
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isLitHere
                  ? NightMatchColors.accent
                  : NightMatchColors.raisedHigh,
            ),
            child: Text(
              '${room.room + 1}',
              style: context.matchText.digits.copyWith(
                fontSize: 12,
                color: isLitHere
                    ? NightMatchColors.onAccent
                    : isLit
                    ? NightMatchColors.muted
                    : NightMatchColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.question,
                  style: context.matchText.caption.copyWith(
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  room.answer?.name ?? '',
                  style: context.matchText.label.copyWith(
                    color: NightMatchColors.ink,
                  ),
                ),
                if (hop.isNotEmpty)
                  Text(
                    hop,
                    style: context.matchText.caption.copyWith(fontSize: 10.5),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: MatchSpacing.small),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// A small tag beside a revealed room: accent "قفزتها", a filled "أنت" or rival name, or a faint
/// "موصلتش".
class ThreadRoomTag extends StatelessWidget {
  const ThreadRoomTag({
    required this.label,
    required this.background,
    required this.color,
    this.borderColor,
    super.key,
  });

  final String label;
  final Color background;
  final Color color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 44),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: borderColor == null ? null : Border.all(color: borderColor!),
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: context.matchText.caption.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}
