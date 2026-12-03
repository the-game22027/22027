import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_line_painter.dart';

/// How the thread behind الخيط reacts (artboard `ThreadLine`, its `mode`): warm white before a
/// thread, accent while racing, red when locked out, green on a right answer or a won thread.
enum ThreadMode { calm, play, wrong, right, jump, win, lose }

/// The thread world: five doors on one line, lit as far as you got, with your dot and the
/// rival's (`design/preview/project/ThreadLine.dc.html`).
class ThreadWorld extends StatelessWidget {
  const ThreadWorld({
    super.key,
    this.mode = ThreadMode.play,
    this.myRoom = 0,
    this.rivalRoom = 0,
    this.presence = WorldPresence.full,
  });

  final ThreadMode mode;

  /// 0-based; 5 is the end of the thread.
  final int myRoom;
  final int rivalRoom;
  final WorldPresence presence;

  @override
  Widget build(BuildContext context) {
    final digits = context.matchText.digits;
    return GameWorld<ThreadLook>(
      look: ThreadLook.forMode(mode, myRoom: myRoom, rivalRoom: rivalRoom),
      baseColor: NightMatchColors.pitchNight,
      paintLook: (look) => ThreadLinePainter(look, digits),
      presence: presence,
    );
  }
}

/// The numbers [ThreadLinePainter] reads (`ThreadLine.dc.html`, its `looks` table).
@immutable
class ThreadLook implements WorldLook<ThreadLook> {
  const ThreadLook({
    required this.light,
    required this.glow,
    required this.tint,
    required this.myRoom,
    required this.rivalRoom,
  });

  factory ThreadLook.forMode(
    ThreadMode mode, {
    required int myRoom,
    required int rivalRoom,
  }) {
    final (light, glow, tint) = switch (mode) {
      ThreadMode.calm => (NightMatchColors.floodlight, 0.08, 0.0),
      ThreadMode.play => (NightMatchColors.accent, 0.06, 0.0),
      ThreadMode.wrong => (NightMatchColors.wrong, 0.14, 0.04),
      ThreadMode.right => (NightMatchColors.right, 0.12, 0.0),
      ThreadMode.jump => (NightMatchColors.accent, 0.18, 0.0),
      ThreadMode.win => (NightMatchColors.right, 0.20, 0.0),
      ThreadMode.lose => (NightMatchColors.wrong, 0.16, 0.04),
    };
    return ThreadLook(
      light: light,
      glow: glow,
      tint: tint,
      myRoom: myRoom.clamp(0, 5),
      rivalRoom: rivalRoom.clamp(0, 5),
    );
  }

  /// The colour of the lit thread and the glow.
  final Color light;

  /// Opacities, 0..1.
  final double glow;
  final double tint;

  /// Where the two dots stand; they move at once, only the colours blend.
  final int myRoom;
  final int rivalRoom;

  @override
  ThreadLook blendTowards(ThreadLook target, double progress) => ThreadLook(
    light: blendColor(light, target.light, progress),
    glow: blendNumber(glow, target.glow, progress),
    tint: blendNumber(tint, target.tint, progress),
    myRoom: target.myRoom,
    rivalRoom: target.rivalRoom,
  );

  @override
  bool operator ==(Object other) =>
      other is ThreadLook &&
      other.light == light &&
      other.glow == glow &&
      other.tint == tint &&
      other.myRoom == myRoom &&
      other.rivalRoom == rivalRoom;

  @override
  int get hashCode => Object.hash(light, glow, tint, myRoom, rivalRoom);
}
