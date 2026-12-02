import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_look.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_looks.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_painter.dart';

/// How the pitch behind الهجمة reacts (artboard `HexField`, its `mode`).
enum HexFieldMode {
  calm,
  myPick,
  rivalPick,
  race,
  clear,
  locked,
  claimedMe,
  claimedRival,
  win,
  loss,
}

/// The hex world: a pitch with a faint hex mesh, your attack from goal to goal and the rival's
/// from touchline to touchline (`design/preview/project/HexField.dc.html`).
class HexFieldWorld extends StatelessWidget {
  const HexFieldWorld({
    super.key,
    this.mode = HexFieldMode.myPick,
    this.presence = WorldPresence.full,
  });

  final HexFieldMode mode;
  final WorldPresence presence;

  @override
  Widget build(BuildContext context) => GameWorld<HexFieldLook>(
    look: findHexFieldLook(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: HexFieldPainter.new,
    presence: presence,
  );
}
