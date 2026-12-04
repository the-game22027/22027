import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_painter.dart';

/// How the card table behind مين معاه؟ reacts (artboard `MeenWorld`): calm before the match,
/// warm while picking, faint green during play, bright green on a catch, red when caught,
/// gold on a star or at the end.
enum MeenMode { calm, pick, play, win, lose, star }

/// The card-table world under one lamp (`design/preview/project/MeenWorld.dc.html`).
class MeenWorld extends StatelessWidget {
  const MeenWorld({
    super.key,
    this.mode = MeenMode.play,
    this.presence = WorldPresence.full,
    this.child,
  });

  final MeenMode mode;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<MeenLook>(
    look: MeenLook.forMode(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: MeenPainter.new,
    presence: presence,
    child: child,
  );
}

@immutable
class MeenLook implements WorldLook<MeenLook> {
  const MeenLook({
    required this.light,
    required this.felt,
    required this.lamp,
    required this.rim,
    required this.card,
    required this.tint,
  });

  factory MeenLook.forMode(MeenMode mode) => switch (mode) {
    MeenMode.calm => _look(NightMatchColors.chalk, 0.05, 0.05, 0.06, 0.08, 0),
    MeenMode.pick => _look(
      NightMatchColors.yellowCard,
      0.08,
      0.09,
      0.08,
      0.14,
      0,
    ),
    MeenMode.play => _look(NightMatchColors.right, 0.07, 0.06, 0.07, 0.10, 0),
    MeenMode.win => _look(NightMatchColors.right, 0.18, 0.14, 0.14, 0.24, 0),
    MeenMode.lose => _look(
      NightMatchColors.wrong,
      0.14,
      0.10,
      0.11,
      0.20,
      0.04,
    ),
    MeenMode.star => _look(
      NightMatchColors.yellowCard,
      0.20,
      0.20,
      0.16,
      0.28,
      0,
    ),
  };

  static MeenLook _look(
    Color light,
    double felt,
    double lamp,
    double rim,
    double card,
    double tint,
  ) => MeenLook(
    light: light,
    felt: felt,
    lamp: lamp,
    rim: rim,
    card: card,
    tint: tint,
  );

  final Color light;
  final double felt;
  final double lamp;
  final double rim;
  final double card;
  final double tint;

  @override
  MeenLook blendTowards(MeenLook target, double progress) => MeenLook(
    light: blendColor(light, target.light, progress),
    felt: blendNumber(felt, target.felt, progress),
    lamp: blendNumber(lamp, target.lamp, progress),
    rim: blendNumber(rim, target.rim, progress),
    card: blendNumber(card, target.card, progress),
    tint: blendNumber(tint, target.tint, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is MeenLook &&
      other.light == light &&
      other.felt == felt &&
      other.lamp == lamp &&
      other.rim == rim &&
      other.card == card &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(light, felt, lamp, rim, card, tint);
}
