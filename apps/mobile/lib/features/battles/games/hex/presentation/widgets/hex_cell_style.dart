import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// Who holds a cell, from the viewer's side.
enum HexCellOwner { none, mine, rival }

/// How one hex cell looks: its fill, edge, dashes and letter colour (`HexPlay` and `HexResult`).
@immutable
class HexCellStyle {
  const HexCellStyle({
    required this.fill,
    required this.stroke,
    required this.strokeWidth,
    required this.letterColor,
    this.isDashed = false,
  });

  /// During play: taken cells in full colour, the racing cell lit, open cells you may pick and
  /// the rival's cells you may clear marked.
  factory HexCellStyle.forPlay({
    required HexCellOwner owner,
    bool isRacing = false,
    bool isPickable = false,
    bool isClearTarget = false,
  }) {
    if (isRacing) {
      return const HexCellStyle(
        fill: NightMatchColors.raisedHigh,
        stroke: NightMatchColors.accent,
        strokeWidth: 2.8,
        letterColor: NightMatchColors.accent,
      );
    }
    if (isClearTarget) {
      return HexCellStyle(
        fill: NightMatchColors.rival.withValues(alpha: 0.28),
        stroke: NightMatchColors.accent,
        strokeWidth: 2.4,
        letterColor: NightMatchColors.accent,
        isDashed: true,
      );
    }
    return switch (owner) {
      HexCellOwner.mine => HexCellStyle(
        fill: NightMatchColors.accent,
        stroke: _lighter(NightMatchColors.accent, 0.45),
        strokeWidth: 1.4,
        letterColor: NightMatchColors.onAccent,
      ),
      HexCellOwner.rival => HexCellStyle(
        fill: NightMatchColors.rival,
        stroke: _lighter(NightMatchColors.rival, 0.35),
        strokeWidth: 1.4,
        letterColor: NightMatchColors.pitchNight,
      ),
      HexCellOwner.none when isPickable => HexCellStyle(
        fill: Color.lerp(
          NightMatchColors.raised,
          NightMatchColors.raisedHigh,
          0.5,
        )!,
        stroke: NightMatchColors.accent.withValues(alpha: 0.34),
        strokeWidth: 1.5,
        letterColor: NightMatchColors.ink,
      ),
      HexCellOwner.none => HexCellStyle(
        fill: NightMatchColors.raised,
        stroke: NightMatchColors.chalk.withValues(alpha: 0.18),
        strokeWidth: 1.4,
        letterColor: NightMatchColors.ink,
      ),
    };
  }

  /// After the board: the winning path in full colour, the other taken cells softer.
  factory HexCellStyle.forResult({
    required HexCellOwner owner,
    required bool isOnPath,
  }) {
    final color = owner == HexCellOwner.mine
        ? NightMatchColors.accent
        : NightMatchColors.rival;
    if (owner == HexCellOwner.none) {
      return HexCellStyle(
        fill: NightMatchColors.raised,
        stroke: NightMatchColors.chalk.withValues(alpha: 0.15),
        strokeWidth: 1.2,
        letterColor: NightMatchColors.muted,
      );
    }
    return isOnPath
        ? HexCellStyle(
            fill: color,
            stroke: _lighter(color, 0.8),
            strokeWidth: 2.4,
            letterColor: owner == HexCellOwner.mine
                ? NightMatchColors.onAccent
                : NightMatchColors.pitchNight,
          )
        : HexCellStyle(
            fill: color.withValues(alpha: 0.40),
            stroke: color,
            strokeWidth: 1.4,
            letterColor: NightMatchColors.ink,
          );
  }

  final Color fill;
  final Color stroke;
  final double strokeWidth;
  final Color letterColor;

  /// The dashed edge of a cell you may clear (`stroke-dasharray="4 3"`).
  final bool isDashed;
}

Color _lighter(Color color, double towardsWhite) =>
    Color.lerp(color, NightMatchColors.ink, towardsWhite)!;
