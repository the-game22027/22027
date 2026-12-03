import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_painter.dart';

/// How the pressing pitch (`HighPress.dc.html`) reacts to the round.
enum HighPressMode { calm, myTurn, rivalTurn, prove, win, lose }

/// The pressing rings world behind الضغط العالي (`design/preview/project/HighPress.dc.html`):
/// up to 5 concentric rings of pressers closing in on the ball as `depth` grows.
class HighPressWorld extends StatelessWidget {
  const HighPressWorld({
    super.key,
    this.mode = HighPressMode.myTurn,
    this.depth = 1,
    this.presence = WorldPresence.full,
    this.child,
  });

  final HighPressMode mode;
  final int depth;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<HighPressLook>(
    look: HighPressLook.forMode(mode, depth: depth.clamp(1, 5)),
    baseColor: NightMatchColors.pitchNight,
    paintLook: HighPressPainter.new,
    presence: presence,
    child: child,
  );
}

/// The numbers `HighPressPainter` reads (`HighPress.dc.html` `looks` table).
@immutable
class HighPressLook implements WorldLook<HighPressLook> {
  const HighPressLook({
    required this.accent,
    required this.linesColor,
    required this.glowColor,
    required this.tintColor,
    required this.depth,
  });

  factory HighPressLook.forMode(HighPressMode mode, {int depth = 1}) {
    final (accent, lines, glow, tint) = switch (mode) {
      HighPressMode.calm => (
        NightMatchColors.chalk,
        NightMatchColors.chalk.withValues(alpha: 0.07),
        NightMatchColors.chalk.withValues(alpha: 0.05),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      HighPressMode.myTurn => (
        NightMatchColors.accent,
        NightMatchColors.chalk.withValues(alpha: 0.07),
        NightMatchColors.accent.withValues(alpha: 0.10),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      HighPressMode.rivalTurn => (
        NightMatchColors.rival,
        NightMatchColors.chalk.withValues(alpha: 0.07),
        NightMatchColors.rival.withValues(alpha: 0.10),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      HighPressMode.prove => (
        NightMatchColors.ink,
        NightMatchColors.chalk.withValues(alpha: 0.10),
        NightMatchColors.ink.withValues(alpha: 0.14),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      HighPressMode.win => (
        NightMatchColors.right,
        NightMatchColors.right.withValues(alpha: 0.12),
        NightMatchColors.right.withValues(alpha: 0.20),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      HighPressMode.lose => (
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.10),
        NightMatchColors.wrong.withValues(alpha: 0.16),
        NightMatchColors.wrong.withValues(alpha: 0.04),
      ),
    };
    return HighPressLook(
      accent: accent,
      linesColor: lines,
      glowColor: glow,
      tintColor: tint,
      depth: depth.toDouble(),
    );
  }

  final Color accent;
  final Color linesColor;
  final Color glowColor;
  final Color tintColor;
  final double depth;

  @override
  HighPressLook blendTowards(HighPressLook target, double progress) =>
      HighPressLook(
        accent: blendColor(accent, target.accent, progress),
        linesColor: blendColor(linesColor, target.linesColor, progress),
        glowColor: blendColor(glowColor, target.glowColor, progress),
        tintColor: blendColor(tintColor, target.tintColor, progress),
        depth: blendNumber(depth, target.depth, progress),
      );

  @override
  bool operator ==(Object other) =>
      other is HighPressLook &&
      other.accent == accent &&
      other.linesColor == linesColor &&
      other.glowColor == glowColor &&
      other.tintColor == tintColor &&
      other.depth == depth;

  @override
  int get hashCode =>
      Object.hash(accent, linesColor, glowColor, tintColor, depth);
}
