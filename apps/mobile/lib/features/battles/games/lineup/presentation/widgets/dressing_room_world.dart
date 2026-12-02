import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/dressing_room_painter.dart';

/// How the dressing room (`DressingRoom.dc.html`) reacts to the lineup round.
enum DressingRoomMode { calm, play, wrong, unmasked, win, lose }

/// The dressing room behind التشكيلة (`design/preview/project/DressingRoom.dc.html`):
/// 11 locker bays on two walls, lit in accent for my starters and orange for my opponent's.
class DressingRoomWorld extends StatelessWidget {
  const DressingRoomWorld({
    super.key,
    this.mode = DressingRoomMode.play,
    this.mine = 0,
    this.rival = 0,
    this.presence = WorldPresence.full,
    this.child,
  });

  final DressingRoomMode mode;
  final int mine;
  final int rival;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final safeMine = mine.clamp(0, 11);
    final safeRival = rival.clamp(0, 11 - safeMine);
    return GameWorld<DressingRoomLook>(
      look: DressingRoomLook.forMode(mode, mine: safeMine, rival: safeRival),
      baseColor: NightMatchColors.pitchNight,
      paintLook: DressingRoomPainter.new,
      presence: presence,
      child: child,
    );
  }
}

/// The numbers `DressingRoomPainter` reads (`DressingRoom.dc.html` `looks` table).
@immutable
class DressingRoomLook implements WorldLook<DressingRoomLook> {
  const DressingRoomLook({
    required this.linesColor,
    required this.glowColor,
    required this.tintColor,
    required this.mineCount,
    required this.rivalCount,
  });

  factory DressingRoomLook.forMode(
    DressingRoomMode mode, {
    int mine = 0,
    int rival = 0,
  }) {
    final (lines, glow, tint) = switch (mode) {
      DressingRoomMode.calm => (
        NightMatchColors.chalk.withValues(alpha: 0.07),
        NightMatchColors.floodlight.withValues(alpha: 0.10),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      DressingRoomMode.play => (
        NightMatchColors.chalk.withValues(alpha: 0.06),
        NightMatchColors.floodlight.withValues(alpha: 0.06),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      DressingRoomMode.wrong => (
        NightMatchColors.wrong.withValues(alpha: 0.10),
        NightMatchColors.wrong.withValues(alpha: 0.14),
        NightMatchColors.wrong.withValues(alpha: 0.04),
      ),
      DressingRoomMode.unmasked => (
        NightMatchColors.right.withValues(alpha: 0.10),
        NightMatchColors.right.withValues(alpha: 0.16),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      DressingRoomMode.win => (
        NightMatchColors.right.withValues(alpha: 0.12),
        NightMatchColors.right.withValues(alpha: 0.20),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ),
      DressingRoomMode.lose => (
        NightMatchColors.wrong.withValues(alpha: 0.10),
        NightMatchColors.wrong.withValues(alpha: 0.16),
        NightMatchColors.wrong.withValues(alpha: 0.04),
      ),
    };
    return DressingRoomLook(
      linesColor: lines,
      glowColor: glow,
      tintColor: tint,
      mineCount: mine.toDouble(),
      rivalCount: rival.toDouble(),
    );
  }

  final Color linesColor;
  final Color glowColor;
  final Color tintColor;
  final double mineCount;
  final double rivalCount;

  @override
  DressingRoomLook blendTowards(DressingRoomLook target, double progress) =>
      DressingRoomLook(
        linesColor: blendColor(linesColor, target.linesColor, progress),
        glowColor: blendColor(glowColor, target.glowColor, progress),
        tintColor: blendColor(tintColor, target.tintColor, progress),
        mineCount: blendNumber(mineCount, target.mineCount, progress),
        rivalCount: blendNumber(rivalCount, target.rivalCount, progress),
      );

  @override
  bool operator ==(Object other) =>
      other is DressingRoomLook &&
      other.linesColor == linesColor &&
      other.glowColor == glowColor &&
      other.tintColor == tintColor &&
      other.mineCount == mineCount &&
      other.rivalCount == rivalCount;

  @override
  int get hashCode =>
      Object.hash(linesColor, glowColor, tintColor, mineCount, rivalCount);
}
