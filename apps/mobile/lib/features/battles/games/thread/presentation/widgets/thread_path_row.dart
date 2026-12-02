import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "خيطك:" in `ThreadPlay`: the last three rooms you passed, older ones folded into a "+N"
/// chip. A room shows what you sent for it, or "قفزة" for the room the jump skipped.
class ThreadPathRow extends StatelessWidget {
  const ThreadPathRow({
    required this.passedRooms,
    required this.typedByRoom,
    this.jumpedFromRoom,
    super.key,
  });

  /// How many rooms you passed (your room number, capped at the room count).
  final int passedRooms;
  final Map<int, String> typedByRoom;
  final int? jumpedFromRoom;

  static const _shownKnots = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = context.matchText.caption.copyWith(fontSize: 11.5);
    final firstShown = (passedRooms - _shownKnots).clamp(0, passedRooms);
    return SizedBox(
      height: 34,
      child: Row(
        children: [
          Text(l10n.threadPathLabel, style: style),
          const SizedBox(width: 6),
          if (passedRooms == 0)
            Expanded(
              child: Text(
                l10n.threadPathEmpty,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            )
          else
            Expanded(
              child: ClipRect(
                child: Row(
                  children: [
                    if (firstShown > 0) _Knot(label: '+$firstShown'),
                    for (var room = firstShown; room < passedRooms; room++) ...[
                      if (room > firstShown || firstShown > 0) const _Arrow(),
                      _Knot(
                        label: room == jumpedFromRoom
                            ? l10n.threadPathJump
                            : typedByRoom[room] ?? '${room + 1}',
                        isPassed: true,
                        isJump: room == jumpedFromRoom,
                      ),
                    ],
                    const _Arrow(),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The thread runs on in reading order: the arrow points left in Arabic, right in English.
class _Arrow extends StatelessWidget {
  const _Arrow();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
    child: AppIcon(
      AppIcons.arrowEndSmall,
      size: 12,
      color: NightMatchColors.accent.withValues(alpha: 0.7),
    ),
  );
}

class _Knot extends StatelessWidget {
  const _Knot({
    required this.label,
    this.isPassed = false,
    this.isJump = false,
  });

  final String label;
  final bool isPassed;
  final bool isJump;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: isJump
          ? NightMatchColors.accent.withValues(alpha: 0.12)
          : NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: Border.all(
        color: isJump
            ? NightMatchColors.accent.withValues(alpha: 0.6)
            : isPassed
            ? NightMatchColors.accent.withValues(alpha: 0.45)
            : NightMatchColors.line,
      ),
    ),
    child: Text(
      label,
      maxLines: 1,
      style: context.matchText.label.copyWith(
        fontSize: 12,
        color: isJump
            ? NightMatchColors.accent
            : isPassed
            ? NightMatchColors.ink
            : NightMatchColors.muted,
      ),
    ),
  );
}
