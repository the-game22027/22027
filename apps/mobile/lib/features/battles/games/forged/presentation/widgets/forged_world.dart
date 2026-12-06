import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_desk_painter.dart';

/// How the forger's desk behind مضروبة reacts (artboard `ForgedDesk`, its `mode`): a lamp and
/// the pen while you forge, the lens while you investigate, a green stamp when the lie was
/// caught or the card was clean, a red one when it got through.
enum ForgedMode { calm, forge, investigate, found, clean, fooled }

/// The desk: two tilted sheets, a pen, a lens and a big stamp (`ForgedDesk.dc.html`).
class ForgedWorld extends StatelessWidget {
  const ForgedWorld({
    required this.stampText,
    super.key,
    this.mode = ForgedMode.forge,
    this.presence = WorldPresence.full,
  });

  final ForgedMode mode;

  /// The word on the big stamp (`stamp` of the artboard's `looks` table).
  final String stampText;
  final WorldPresence presence;

  @override
  Widget build(BuildContext context) => GameWorld<ForgedLook>(
    look: ForgedLook.forMode(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: (look) => ForgedDeskPainter(look, stampText: stampText),
    presence: presence,
  );
}

/// The numbers [ForgedDeskPainter] reads (`ForgedDesk.dc.html`, its `looks` table).
@immutable
class ForgedLook implements WorldLook<ForgedLook> {
  const ForgedLook({
    required this.light,
    required this.glow,
    required this.glowLeft,
    required this.glowTop,
    required this.lamp,
    required this.pen,
    required this.lens,
    required this.scan,
    required this.stamp,
    required this.tint,
  });

  factory ForgedLook.forMode(ForgedMode mode) => switch (mode) {
    ForgedMode.calm => _look(NightMatchColors.chalk, .05, -125, 110, .03),
    ForgedMode.forge => _look(
      NightMatchColors.accent,
      .10,
      -20,
      -120,
      .11,
      pen: .45,
      lens: .06,
      stamp: .06,
    ),
    ForgedMode.investigate => _look(
      NightMatchColors.rival,
      .09,
      -125,
      110,
      .03,
      pen: .06,
      lens: .40,
      scan: .09,
    ),
    ForgedMode.found || ForgedMode.clean => _look(
      NightMatchColors.right,
      mode == ForgedMode.found ? .16 : .14,
      -125,
      90,
      .05,
      pen: .06,
      lens: .30,
      stamp: .16,
    ),
    ForgedMode.fooled => _look(
      NightMatchColors.wrong,
      .15,
      -125,
      90,
      .05,
      pen: .30,
      lens: .06,
      stamp: .22,
      tint: .04,
    ),
  };

  static ForgedLook _look(
    Color light,
    double glow,
    double glowLeft,
    double glowTop,
    double lamp, {
    double pen = .10,
    double lens = .08,
    double scan = 0,
    double stamp = .05,
    double tint = 0,
  }) => ForgedLook(
    light: light,
    glow: glow,
    glowLeft: glowLeft,
    glowTop: glowTop,
    lamp: lamp,
    pen: pen,
    lens: lens,
    scan: scan,
    stamp: stamp,
    tint: tint,
  );

  /// The colour of the glow, the lamp and the stamp.
  final Color light;

  /// Where the glow sits on the 390 × 844 artboard.
  final double glowLeft;
  final double glowTop;

  /// Opacities, 0..1; the pen is always the accent, the lens always the rival colour.
  final double glow;
  final double lamp;
  final double pen;
  final double lens;
  final double scan;
  final double stamp;
  final double tint;

  @override
  ForgedLook blendTowards(ForgedLook target, double progress) => ForgedLook(
    light: blendColor(light, target.light, progress),
    glow: blendNumber(glow, target.glow, progress),
    glowLeft: blendNumber(glowLeft, target.glowLeft, progress),
    glowTop: blendNumber(glowTop, target.glowTop, progress),
    lamp: blendNumber(lamp, target.lamp, progress),
    pen: blendNumber(pen, target.pen, progress),
    lens: blendNumber(lens, target.lens, progress),
    scan: blendNumber(scan, target.scan, progress),
    stamp: blendNumber(stamp, target.stamp, progress),
    tint: blendNumber(tint, target.tint, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is ForgedLook &&
      other.light == light &&
      other.glow == glow &&
      other.glowLeft == glowLeft &&
      other.glowTop == glowTop &&
      other.lamp == lamp &&
      other.pen == pen &&
      other.lens == lens &&
      other.scan == scan &&
      other.stamp == stamp &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(
    light,
    glow,
    glowLeft,
    glowTop,
    lamp,
    pen,
    lens,
    scan,
    stamp,
    tint,
  );
}
