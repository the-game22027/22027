import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/minefield_painter.dart';

/// Visual state of [MinefieldWorld] (`Minefield.dc.html`).
enum MinefieldMode { bury, play, rival, scan, boom, win }

/// Palette for each [MinefieldMode], derived from [NightMatchColors].
@immutable
class MinefieldLook implements WorldLook<MinefieldLook> {
  const MinefieldLook({
    required this.topGlow,
    required this.centerGlow,
    required this.pitchLine,
    required this.radarRing,
    required this.mineStroke,
    required this.blastStroke,
    required this.tint,
  });

  final Color topGlow;
  final Color centerGlow;
  final Color pitchLine;
  final Color radarRing;
  final Color mineStroke;
  final Color blastStroke;
  final Color tint;

  factory MinefieldLook.of(MinefieldMode mode) => switch (mode) {
    MinefieldMode.bury => MinefieldLook(
      topGlow: NightMatchColors.accent.withValues(alpha: 0.12),
      centerGlow: NightMatchColors.accent.withValues(alpha: 0.06),
      pitchLine: NightMatchColors.chalk.withValues(alpha: 0.07),
      radarRing: NightMatchColors.accent.withValues(alpha: 0.12),
      mineStroke: NightMatchColors.accent.withValues(alpha: 0.22),
      blastStroke: NightMatchColors.wrong.withValues(alpha: 0),
      tint: NightMatchColors.pitchNight.withValues(alpha: 0),
    ),
    MinefieldMode.play => MinefieldLook(
      topGlow: NightMatchColors.accent.withValues(alpha: 0.08),
      centerGlow: NightMatchColors.chalk.withValues(alpha: 0.04),
      pitchLine: NightMatchColors.chalk.withValues(alpha: 0.06),
      radarRing: NightMatchColors.chalk.withValues(alpha: 0.07),
      mineStroke: NightMatchColors.chalk.withValues(alpha: 0.10),
      blastStroke: NightMatchColors.wrong.withValues(alpha: 0),
      tint: NightMatchColors.pitchNight.withValues(alpha: 0),
    ),
    MinefieldMode.rival => MinefieldLook(
      topGlow: NightMatchColors.rival.withValues(alpha: 0.13),
      centerGlow: NightMatchColors.rival.withValues(alpha: 0.06),
      pitchLine: NightMatchColors.chalk.withValues(alpha: 0.06),
      radarRing: NightMatchColors.rival.withValues(alpha: 0.14),
      mineStroke: NightMatchColors.rival.withValues(alpha: 0.16),
      blastStroke: NightMatchColors.wrong.withValues(alpha: 0),
      tint: NightMatchColors.pitchNight.withValues(alpha: 0),
    ),
    MinefieldMode.scan => MinefieldLook(
      topGlow: NightMatchColors.yellowCard.withValues(alpha: 0.14),
      centerGlow: NightMatchColors.yellowCard.withValues(alpha: 0.12),
      pitchLine: NightMatchColors.chalk.withValues(alpha: 0.06),
      radarRing: NightMatchColors.yellowCard.withValues(alpha: 0.28),
      mineStroke: NightMatchColors.yellowCard.withValues(alpha: 0.24),
      blastStroke: NightMatchColors.wrong.withValues(alpha: 0),
      tint: NightMatchColors.yellowCard.withValues(alpha: 0.03),
    ),
    MinefieldMode.boom => MinefieldLook(
      topGlow: NightMatchColors.wrong.withValues(alpha: 0.20),
      centerGlow: NightMatchColors.wrong.withValues(alpha: 0.20),
      pitchLine: NightMatchColors.wrong.withValues(alpha: 0.10),
      radarRing: NightMatchColors.wrong.withValues(alpha: 0.26),
      mineStroke: NightMatchColors.wrong.withValues(alpha: 0.34),
      blastStroke: NightMatchColors.wrong.withValues(alpha: 0.38),
      tint: NightMatchColors.wrong.withValues(alpha: 0.06),
    ),
    MinefieldMode.win => MinefieldLook(
      topGlow: NightMatchColors.right.withValues(alpha: 0.20),
      centerGlow: NightMatchColors.accent.withValues(alpha: 0.14),
      pitchLine: NightMatchColors.chalk.withValues(alpha: 0.12),
      radarRing: NightMatchColors.right.withValues(alpha: 0.24),
      mineStroke: NightMatchColors.accent.withValues(alpha: 0.28),
      blastStroke: NightMatchColors.wrong.withValues(alpha: 0),
      tint: NightMatchColors.pitchNight.withValues(alpha: 0),
    ),
  };

  @override
  MinefieldLook blendTowards(MinefieldLook target, double progress) =>
      MinefieldLook(
        topGlow: blendColor(topGlow, target.topGlow, progress),
        centerGlow: blendColor(centerGlow, target.centerGlow, progress),
        pitchLine: blendColor(pitchLine, target.pitchLine, progress),
        radarRing: blendColor(radarRing, target.radarRing, progress),
        mineStroke: blendColor(mineStroke, target.mineStroke, progress),
        blastStroke: blendColor(blastStroke, target.blastStroke, progress),
        tint: blendColor(tint, target.tint, progress),
      );

  @override
  bool operator ==(Object other) =>
      other is MinefieldLook &&
      other.topGlow == topGlow &&
      other.centerGlow == centerGlow &&
      other.pitchLine == pitchLine &&
      other.radarRing == radarRing &&
      other.mineStroke == mineStroke &&
      other.blastStroke == blastStroke &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(
    topGlow,
    centerGlow,
    pitchLine,
    radarRing,
    mineStroke,
    blastStroke,
    tint,
  );
}

/// Animated night-pitch minefield backdrop (`Minefield.dc.html`).
class MinefieldWorld extends StatelessWidget {
  const MinefieldWorld({this.mode = MinefieldMode.play, super.key});

  final MinefieldMode mode;

  @override
  Widget build(BuildContext context) => GameWorld<MinefieldLook>(
    look: MinefieldLook.of(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: (look) => MinefieldPainter(look: look),
  );
}
