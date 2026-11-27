import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/core/design/worlds/world_look.dart';

/// The pitch at night under the floodlights: behind splash, sign-in, the app shell and the
/// screens every battle shares (`design/preview/project/Pitch.dc.html`).
class PitchWorld extends StatelessWidget {
  const PitchWorld({
    super.key,
    this.lightsOn = true,
    this.presence = WorldPresence.full,
    this.child,
  });

  /// Off only at the start of the splash; the floodlights then come on.
  final bool lightsOn;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<PitchLook>(
    look: PitchLook.forLights(lightsOn: lightsOn),
    baseColor: NightMatchColors.pitchNight,
    paintLook: PitchPainter.new,
    presence: presence,
    child: child,
  );
}

/// The pitch with its floodlights off or on.
@immutable
class PitchLook implements WorldLook<PitchLook> {
  const PitchLook({
    required this.glow,
    required this.markings,
    required this.lamp,
    required this.lampGlow,
  });

  factory PitchLook.forLights({required bool lightsOn}) =>
      lightsOn ? lightsOnLook : lightsOffLook;

  static const lightsOnLook = PitchLook(
    glow: 1,
    markings: 1,
    lamp: Color(0xFFFFF5DB),
    lampGlow: Color(0xE6FFEDB2),
  );
  static const lightsOffLook = PitchLook(
    glow: 0,
    markings: 0.3,
    lamp: Color(0xFF3D4A42),
    lampGlow: Color(0x00FFEDB2),
  );

  /// Strength of the floodlight wash over the top half (0–1).
  final double glow;

  /// Strength of the chalk markings (0–1).
  final double markings;
  final Color lamp;
  final Color lampGlow;

  @override
  PitchLook blendTowards(PitchLook target, double progress) => PitchLook(
    glow: blendNumber(glow, target.glow, progress),
    markings: blendNumber(markings, target.markings, progress),
    lamp: blendColor(lamp, target.lamp, progress),
    lampGlow: blendColor(lampGlow, target.lampGlow, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is PitchLook &&
      other.glow == glow &&
      other.markings == markings &&
      other.lamp == lamp &&
      other.lampGlow == lampGlow;

  @override
  int get hashCode => Object.hash(glow, markings, lamp, lampGlow);
}

/// Draws [look] with the artboard's numbers.
class PitchPainter extends CustomPainter {
  PitchPainter(this.look);

  final PitchLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    const light = Color(0xFFFFF2D1);
    paintRadialGlow(
      canvas,
      space.rect(-185, -360, 760, 620),
      colors: [
        light.withValues(alpha: 0.20 * look.glow),
        light.withValues(alpha: 0.06 * look.glow),
        light.withValues(alpha: 0),
      ],
      stops: const [0, 0.55, 1],
    );
    _paintLampBanks(canvas, space);
    _paintMarkings(canvas, space, size.width);
  }

  /// Five lamps in the top corners, 6 px wide with 4 px between them.
  void _paintLampBanks(Canvas canvas, DesignSpace space) {
    final centers = [
      for (var index = 0; index < 5; index++) ...[
        space.point(27 + index * 10.0, 61),
        space.point(DesignSpace.artboardWidth - 27 - index * 10.0, 61),
      ],
    ];
    paintLamps(
      canvas,
      centers,
      radius: space.length(3),
      color: look.lamp,
      glowColor: look.lampGlow,
      glowBlur: space.length(8),
    );
  }

  /// Centre circle, halfway line, centre spot, penalty arc and box (the box runs off the bottom).
  void _paintMarkings(Canvas canvas, DesignSpace space, double width) {
    final chalk = NightMatchColors.chalk.withValues(
      alpha: 0.10 * look.markings,
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.5)
      ..color = chalk;
    final center = space.point(195, 298);
    canvas
      ..drawCircle(center, space.length(149.25), line)
      ..drawRect(
        Rect.fromLTWH(0, space.y(297), width, space.length(1.5)),
        Paint()..color = chalk,
      )
      ..drawCircle(center, space.length(4), Paint()..color = chalk)
      ..drawArc(
        Rect.fromCircle(
          center: space.point(195, 745),
          radius: space.length(54.25),
        ),
        math.pi,
        math.pi,
        false,
        line,
      )
      ..drawRect(space.rect(75.75, 744.75, 238.5, 118.5), line);
  }

  @override
  bool shouldRepaint(PitchPainter oldDelegate) => oldDelegate.look != look;
}
