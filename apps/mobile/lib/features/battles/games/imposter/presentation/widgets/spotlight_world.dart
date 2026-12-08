import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/spotlight_painter.dart';

/// How the table behind الإمبوستر reacts (artboard `Spotlight`, its `mode`): a warm lamp before the
/// clues, accent during them, red for the vote, green or red at the end.
enum SpotlightMode { calm, clue, vote, win, lose }

/// The imposter world: a round table under one lamp, a seat per player (you at the bottom), and
/// the beam on the seat in focus (`design/preview/project/Spotlight.dc.html`).
class SpotlightWorld extends StatelessWidget {
  const SpotlightWorld({
    super.key,
    this.mode = SpotlightMode.clue,
    this.seats = 5,
    this.focus = -1,
    this.presence = WorldPresence.full,
  });

  final SpotlightMode mode;

  /// 4 to 8 around the table.
  final int seats;

  /// The lit seat, 0 = you; -1 for none.
  final int focus;
  final WorldPresence presence;

  @override
  Widget build(BuildContext context) => GameWorld<SpotlightLook>(
    look: SpotlightLook.forMode(mode, seats: seats, focus: focus),
    baseColor: NightMatchColors.pitchNight,
    paintLook: SpotlightPainter.new,
    presence: presence,
  );
}

/// The numbers [SpotlightPainter] reads (`Spotlight.dc.html`, its `looks`).
@immutable
class SpotlightLook implements WorldLook<SpotlightLook> {
  const SpotlightLook({
    required this.light,
    required this.beam,
    required this.tint,
    required this.seats,
    required this.focus,
  });

  factory SpotlightLook.forMode(
    SpotlightMode mode, {
    required int seats,
    required int focus,
  }) {
    final (light, beam, tint) = switch (mode) {
      SpotlightMode.calm => (NightMatchColors.floodlight, 0.10, 0.0),
      SpotlightMode.clue => (NightMatchColors.accent, 0.16, 0.0),
      SpotlightMode.vote => (NightMatchColors.wrong, 0.12, 0.03),
      SpotlightMode.win => (NightMatchColors.right, 0.20, 0.0),
      SpotlightMode.lose => (NightMatchColors.wrong, 0.20, 0.05),
    };
    return SpotlightLook(
      light: light,
      beam: beam,
      tint: tint,
      seats: seats.clamp(4, 8),
      focus: focus,
    );
  }

  final Color light;

  /// Opacities, 0..1.
  final double beam;
  final double tint;
  final int seats;
  final int focus;

  @override
  SpotlightLook blendTowards(SpotlightLook target, double progress) =>
      SpotlightLook(
        light: blendColor(light, target.light, progress),
        beam: blendNumber(beam, target.beam, progress),
        tint: blendNumber(tint, target.tint, progress),
        seats: target.seats,
        focus: target.focus,
      );

  @override
  bool operator ==(Object other) =>
      other is SpotlightLook &&
      other.light == light &&
      other.beam == beam &&
      other.tint == tint &&
      other.seats == seats &&
      other.focus == focus;

  @override
  int get hashCode => Object.hash(light, beam, tint, seats, focus);
}
