import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';

/// The colours `HexFieldPainter` reads (`HexField.dc.html`, its `looks`), alpha included.
@immutable
class HexFieldLook implements WorldLook<HexFieldLook> {
  const HexFieldLook({
    required this.mainGlow,
    required this.westEastGlow,
    required this.northSouthGlow,
    required this.mesh,
    required this.attack,
    required this.rivalAttack,
    required this.dash,
    required this.gap,
    this.tint,
    this.hasClearRing = false,
  });

  final Color mainGlow;
  final Color westEastGlow;
  final Color northSouthGlow;
  final Color mesh;
  final Color attack;
  final Color rivalAttack;

  /// A wash over the whole pitch; null for none.
  final Color? tint;

  /// Your attack line's `stroke-dasharray`; a [dash] of 0 is a solid line.
  final double dash;
  final double gap;
  final bool hasClearRing;

  @override
  HexFieldLook blendTowards(HexFieldLook target, double progress) {
    Color blend(Color from, Color to) => blendColor(from, to, progress);
    return HexFieldLook(
      mainGlow: blend(mainGlow, target.mainGlow),
      westEastGlow: blend(westEastGlow, target.westEastGlow),
      northSouthGlow: blend(northSouthGlow, target.northSouthGlow),
      mesh: blend(mesh, target.mesh),
      attack: blend(attack, target.attack),
      rivalAttack: blend(rivalAttack, target.rivalAttack),
      tint: blend(tint ?? _noTint, target.tint ?? _noTint),
      dash: target.dash,
      gap: target.gap,
      hasClearRing: target.hasClearRing,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HexFieldLook &&
      other.mainGlow == mainGlow &&
      other.westEastGlow == westEastGlow &&
      other.northSouthGlow == northSouthGlow &&
      other.mesh == mesh &&
      other.attack == attack &&
      other.rivalAttack == rivalAttack &&
      other.tint == tint &&
      other.dash == dash &&
      other.gap == gap &&
      other.hasClearRing == hasClearRing;

  @override
  int get hashCode => Object.hash(
    mainGlow,
    westEastGlow,
    northSouthGlow,
    mesh,
    attack,
    rivalAttack,
    tint,
    dash,
    gap,
    hasClearRing,
  );
}

final _noTint = NightMatchColors.pitchNight.withValues(alpha: 0);
