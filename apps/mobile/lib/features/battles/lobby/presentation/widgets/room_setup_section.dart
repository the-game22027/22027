import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A titled block of the room setup, with a small note at the end of the title line.
class RoomSetupSection extends StatelessWidget {
  const RoomSetupSection({
    required this.title,
    required this.child,
    this.note,
    super.key,
  });

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(title, style: context.matchText.label.copyWith(fontSize: 15)),
          if (note != null)
            Text(
              note!,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
      child,
    ],
  );
}

/// A pill the host taps to add a game or pick a topic.
class RoomChoiceChip extends StatelessWidget {
  const RoomChoiceChip({
    required this.label,
    required this.onTap,
    this.tag,
    this.isSelected = false,
    this.isEnabled = true,
    super.key,
  });

  final String label;
  final String? tag;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = !isEnabled
        ? NightMatchColors.disabled
        : isSelected
        ? NightMatchColors.amber
        : NightMatchColors.ink;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      child: GestureDetector(
        onTap: isEnabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? NightMatchColors.amber.withValues(alpha: 0.14)
                : NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
            border: Border.all(
              color: isSelected
                  ? NightMatchColors.amber
                  : NightMatchColors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
              if (tag != null) ...[
                const SizedBox(width: 6),
                Text(
                  tag!,
                  style: context.matchText.digits.copyWith(
                    fontSize: 11,
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
