import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_look.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_world.dart';

/// The artboard's `looks` table for each [AuctionHallMode] (`AuctionHall.dc.html`).
AuctionHallLook findAuctionHallLook(AuctionHallMode mode) => switch (mode) {
  AuctionHallMode.pick => AuctionHallLook(
    topGlow: _c(NightMatchColors.chalk, 0.08),
    stageGlow: _c(NightMatchColors.accent, 0.06),
    tickerEdge: _c(NightMatchColors.chalk, 0.10),
    tickerFill: _c(NightMatchColors.card, 0.45),
    tickerBar: _c(NightMatchColors.chalk, 0.18),
    boardGrid: _c(NightMatchColors.chalk, 0.05),
    podium: _c(NightMatchColors.chalk, 0.10),
  ),
  AuctionHallMode.bid => AuctionHallLook(
    topGlow: _c(NightMatchColors.accent, 0.14),
    stageGlow: _c(NightMatchColors.accent, 0.08),
    tickerEdge: _c(NightMatchColors.accent, 0.22),
    tickerFill: _c(NightMatchColors.accent, 0.05),
    tickerBar: _c(NightMatchColors.accent, 0.34),
    boardGrid: _c(NightMatchColors.chalk, 0.06),
    podium: _c(NightMatchColors.accent, 0.18),
  ),
  AuctionHallMode.prove => AuctionHallLook(
    topGlow: _c(NightMatchColors.accent, 0.12),
    stageGlow: _c(NightMatchColors.right, 0.06),
    tickerEdge: _c(NightMatchColors.accent, 0.18),
    tickerFill: _c(NightMatchColors.card, 0.50),
    tickerBar: _c(NightMatchColors.accent, 0.28),
    boardGrid: _c(NightMatchColors.chalk, 0.05),
    podium: _c(NightMatchColors.chalk, 0.12),
  ),
  AuctionHallMode.allin => AuctionHallLook(
    topGlow: _c(NightMatchColors.yellowCard, 0.26),
    stageGlow: _c(NightMatchColors.accent, 0.20),
    tickerEdge: _c(NightMatchColors.yellowCard, 0.48),
    tickerFill: _c(NightMatchColors.yellowCard, 0.09),
    tickerBar: _c(NightMatchColors.yellowCard, 0.58),
    boardGrid: _c(NightMatchColors.yellowCard, 0.10),
    podium: _c(NightMatchColors.yellowCard, 0.38),
    tint: _c(NightMatchColors.yellowCard, 0.03),
  ),
  AuctionHallMode.steal => AuctionHallLook(
    topGlow: _c(NightMatchColors.rival, 0.20),
    stageGlow: _c(NightMatchColors.accent, 0.14),
    tickerEdge: _c(NightMatchColors.rival, 0.36),
    tickerFill: _c(NightMatchColors.rival, 0.06),
    tickerBar: _c(NightMatchColors.rival, 0.44),
    boardGrid: _c(NightMatchColors.rival, 0.08),
    podium: _c(NightMatchColors.rival, 0.26),
  ),
  AuctionHallMode.bust => AuctionHallLook(
    topGlow: _c(NightMatchColors.wrong, 0.22),
    stageGlow: _c(NightMatchColors.wrong, 0.14),
    tickerEdge: _c(NightMatchColors.wrong, 0.40),
    tickerFill: _c(NightMatchColors.wrong, 0.07),
    tickerBar: _c(NightMatchColors.wrong, 0.48),
    boardGrid: _c(NightMatchColors.wrong, 0.08),
    podium: _c(NightMatchColors.wrong, 0.26),
    tint: _c(NightMatchColors.wrong, 0.05),
  ),
  AuctionHallMode.win => AuctionHallLook(
    topGlow: _c(NightMatchColors.right, 0.22),
    stageGlow: _c(NightMatchColors.accent, 0.18),
    tickerEdge: _c(NightMatchColors.right, 0.42),
    tickerFill: _c(NightMatchColors.right, 0.07),
    tickerBar: _c(NightMatchColors.accent, 0.52),
    boardGrid: _c(NightMatchColors.chalk, 0.08),
    podium: _c(NightMatchColors.accent, 0.34),
  ),
};

Color _c(Color color, double alpha) => color.withValues(alpha: alpha);
