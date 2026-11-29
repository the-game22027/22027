import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A square the host taps in the room setup: a game to add or a topic to pick. A [leading] mark
/// (the game's logo) sits above the [label]; [tag] is a small corner note ("4+", a count).
class RoomChoiceTile extends StatelessWidget {
  const RoomChoiceTile({
    required this.label,
    required this.onTap,
    this.leading,
    this.tag,
    this.accent = NightMatchColors.amber,
    this.isSelected = false,
    this.isEnabled = true,
    super.key,
  });

  final String label;
  final Widget? leading;
  final String? tag;
  final Color accent;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? accent : NightMatchColors.ink;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      child: GestureDetector(
        onTap: isEnabled ? onTap : null,
        child: Opacity(
          opacity: isEnabled ? 1 : 0.4,
          child: Container(
            padding: const EdgeInsets.all(MatchSpacing.small - 2),
            decoration: BoxDecoration(
              color: isSelected
                  ? accent.withValues(alpha: 0.14)
                  : NightMatchColors.card.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              border: Border.all(
                color: isSelected ? accent : NightMatchColors.faintLine,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(height: 6),
                      ],
                      Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: context.matchText.label.copyWith(
                          fontSize: 12,
                          height: 1.25,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                if (tag != null)
                  PositionedDirectional(
                    top: 0,
                    end: 2,
                    child: Text(
                      tag!,
                      style: context.matchText.digits.copyWith(
                        fontSize: 11,
                        color: NightMatchColors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
