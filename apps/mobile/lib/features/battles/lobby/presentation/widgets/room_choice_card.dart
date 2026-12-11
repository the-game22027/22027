import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A row that scrolls sideways with a fixed height, so the setup keeps its place whatever the
/// number of games or topics: only the cards move, nothing can overflow.
class RoomChoiceRow extends StatelessWidget {
  const RoomChoiceRow({required this.cards, super.key});

  static const height = 56.0;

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

/// One game or topic of the room setup: its mark and title, and a round + that turns into a check
/// once it is picked. Only the circle is the button, and the press ripples inside the circle. The
/// card is as wide as its title needs, never cut with dots.
class RoomChoiceCard extends StatelessWidget {
  const RoomChoiceCard({
    required this.buildMark,
    required this.label,
    required this.actionLabel,
    required this.onPressed,
    this.tag,
    this.accent = NightMatchColors.accent,
    this.isPicked = false,
    this.markOnLightDisc = false,
    super.key,
    this.actionKey,
  });

  static const _minWidth = 168.0;
  static const _markSize = 36.0;

  /// Draws the card's mark in the given colour (a game's logo, a topic's ball).
  final Widget Function(Color color) buildMark;
  final String label;
  final String actionLabel;
  final String? tag;
  final Color accent;
  final bool isPicked;

  /// Paints the round mark on a light disc, so a dark competition logo stays readable. Picking
  /// is still shown by the card's accent ring, never by recolouring the logo.
  final bool markOnLightDisc;

  /// Null makes the button unavailable (the room is full).
  final VoidCallback? onPressed;

  /// The key of the round button, for tests.
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(MatchRadius.large);
    return GlassEdge(
      borderRadius: radius,
      color: isPicked
          ? Color.alphaBlend(
              accent.withValues(alpha: 0.12),
              NightMatchColors.card,
            )
          : NightMatchColors.card,
      edgeColor: isPicked ? accent : NightMatchColors.ink,
      child: IntrinsicWidth(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _minWidth),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
            child: Row(
              children: [
                _Circle(
                  color: markOnLightDisc ? NightMatchColors.chalk : accent,
                  isFilled: markOnLightDisc,
                  child: buildMark(accent),
                ),
                const SizedBox(width: MatchSpacing.small),
                Expanded(
                  child: Text(
                    label,
                    style: context.matchText.label.copyWith(fontSize: 13),
                  ),
                ),
                const SizedBox(width: MatchSpacing.medium),
                if (tag != null) ...[
                  Text(
                    tag!,
                    style: context.matchText.digits.copyWith(
                      fontSize: 12,
                      color: NightMatchColors.muted,
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small - 2),
                ],
                Semantics(
                  button: true,
                  selected: isPicked,
                  enabled: onPressed != null,
                  label: actionLabel,
                  excludeSemantics: true,
                  child: _Circle(
                    color: isPicked ? accent : NightMatchColors.chalk,
                    isFilled: isPicked,
                    onTap: onPressed,
                    tapKey: actionKey,
                    child: AppIcon(
                      isPicked ? AppIcons.check : AppIcons.plus,
                      size: 18,
                      color: isPicked
                          ? NightMatchColors.onAccent
                          : NightMatchColors.ink,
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

/// The round mark and the round add button share this size and look.
class _Circle extends StatelessWidget {
  const _Circle({
    required this.color,
    required this.child,
    this.isFilled = false,
    this.onTap,
    this.tapKey,
  });

  final Color color;
  final Widget child;
  final bool isFilled;

  /// Makes the circle a button whose ripple stays inside it.
  final VoidCallback? onTap;
  final Key? tapKey;

  @override
  Widget build(BuildContext context) => Material(
    color: isFilled ? color : color.withValues(alpha: 0.14),
    shape: CircleBorder(side: BorderSide(color: color.withValues(alpha: 0.5))),
    clipBehavior: Clip.antiAlias,
    child: InkResponse(
      key: tapKey,
      onTap: onTap,
      containedInkWell: true,
      customBorder: const CircleBorder(),
      highlightShape: BoxShape.circle,
      radius: RoomChoiceCard._markSize / 2,
      child: SizedBox.square(
        dimension: RoomChoiceCard._markSize,
        child: Center(child: child),
      ),
    ),
  );
}
