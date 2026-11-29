import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A row that scrolls sideways with a fixed height, so the setup keeps its place whatever the
/// number of games or topics: only the cards move, nothing can overflow.
class RoomChoiceRow extends StatelessWidget {
  const RoomChoiceRow({required this.cards, super.key});

  static const height = 128.0;

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: cards.length,
      separatorBuilder: (_, _) => const SizedBox(width: MatchSpacing.small),
      itemBuilder: (_, index) => cards[index],
    ),
  );
}

/// One game or topic of the room setup: its mark and title, and a + button that adds it (a check
/// once it is picked). Only the button acts; the card is a label.
class RoomChoiceCard extends StatelessWidget {
  const RoomChoiceCard({
    required this.buildMark,
    required this.label,
    required this.actionLabel,
    required this.onPressed,
    this.tag,
    this.accent = NightMatchColors.amber,
    this.isPicked = false,
    super.key,
    this.actionKey,
  });

  static const width = 124.0;

  /// Draws the card's mark in the given colour (a game's logo, a topic's ball).
  final Widget Function(Color color) buildMark;
  final String label;
  final String actionLabel;
  final String? tag;
  final Color accent;
  final bool isPicked;

  /// Null makes the button unavailable (the room is full).
  final VoidCallback? onPressed;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: const EdgeInsetsDirectional.all(10),
    decoration: BoxDecoration(
      color: isPicked
          ? accent.withValues(alpha: 0.12)
          : NightMatchColors.card.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(MatchRadius.large),
      border: Border.all(
        color: isPicked ? accent : NightMatchColors.faintLine,
        width: isPicked ? 1.5 : 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(color: accent.withValues(alpha: 0.5)),
              ),
              child: buildMark(accent),
            ),
            const Spacer(),
            if (tag != null)
              Text(
                tag!,
                style: context.matchText.digits.copyWith(
                  fontSize: 12,
                  color: NightMatchColors.muted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.label.copyWith(fontSize: 13, height: 1.25),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Material(
            color: isPicked ? accent : NightMatchColors.raised,
            shape: CircleBorder(
              side: BorderSide(
                color: isPicked ? accent : NightMatchColors.line,
              ),
            ),
            child: IconButton(
              key: actionKey,
              tooltip: actionLabel,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              padding: EdgeInsets.zero,
              icon: AppIcon(
                isPicked ? AppIcons.check : AppIcons.plus,
                size: 18,
              ),
              color: isPicked ? NightMatchColors.onAmber : NightMatchColors.ink,
              disabledColor: NightMatchColors.disabled,
              onPressed: onPressed,
            ),
          ),
        ),
      ],
    ),
  );
}
