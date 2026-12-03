import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_look.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_looks.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_painter.dart';

/// How the hall behind المزاد reacts (artboard `AuctionHall`, its `mode`): accent while bidding,
/// gold on an all-in, orange on a steal, red on a bust, green on a won round.
enum AuctionHallMode { pick, bid, prove, allin, steal, bust, win }

/// The auction hall: price tickers top and bottom, a board grid and a podium
/// (`design/preview/project/AuctionHall.dc.html`).
class AuctionHallWorld extends StatelessWidget {
  const AuctionHallWorld({
    super.key,
    this.mode = AuctionHallMode.bid,
    this.presence = WorldPresence.full,
  });

  final AuctionHallMode mode;
  final WorldPresence presence;

  @override
  Widget build(BuildContext context) => GameWorld<AuctionHallLook>(
    look: findAuctionHallLook(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: AuctionHallPainter.new,
    presence: presence,
  );
}
