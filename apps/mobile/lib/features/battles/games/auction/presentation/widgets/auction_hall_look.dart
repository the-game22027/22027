import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';

/// The colours `AuctionHallPainter` reads (`AuctionHall.dc.html`, its `looks`), alpha included.
@immutable
class AuctionHallLook implements WorldLook<AuctionHallLook> {
  const AuctionHallLook({
    required this.topGlow,
    required this.stageGlow,
    required this.tickerEdge,
    required this.tickerFill,
    required this.tickerBar,
    required this.boardGrid,
    required this.podium,
    this.tint,
  });

  final Color topGlow;
  final Color stageGlow;
  final Color tickerEdge;
  final Color tickerFill;
  final Color tickerBar;
  final Color boardGrid;
  final Color podium;

  /// A wash over the whole hall; null for none.
  final Color? tint;

  @override
  AuctionHallLook blendTowards(AuctionHallLook target, double progress) {
    Color blend(Color from, Color to) => blendColor(from, to, progress);
    return AuctionHallLook(
      topGlow: blend(topGlow, target.topGlow),
      stageGlow: blend(stageGlow, target.stageGlow),
      tickerEdge: blend(tickerEdge, target.tickerEdge),
      tickerFill: blend(tickerFill, target.tickerFill),
      tickerBar: blend(tickerBar, target.tickerBar),
      boardGrid: blend(boardGrid, target.boardGrid),
      podium: blend(podium, target.podium),
      tint: blend(tint ?? _noTint, target.tint ?? _noTint),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuctionHallLook &&
      other.topGlow == topGlow &&
      other.stageGlow == stageGlow &&
      other.tickerEdge == tickerEdge &&
      other.tickerFill == tickerFill &&
      other.tickerBar == tickerBar &&
      other.boardGrid == boardGrid &&
      other.podium == podium &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(
    topGlow,
    stageGlow,
    tickerEdge,
    tickerFill,
    tickerBar,
    boardGrid,
    podium,
    tint,
  );
}

final _noTint = NightMatchColors.pitchNight.withValues(alpha: 0);
