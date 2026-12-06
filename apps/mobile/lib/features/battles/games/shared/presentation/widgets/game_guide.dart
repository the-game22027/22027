/// What a player reads about a game: its name, one line, and how a round goes in three steps
/// (artboards `PlayHome`, `PlayGameSheet` and each game's intro).
library;

import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class GameGuide {
  const GameGuide({
    required this.name,
    required this.tagline,
    required this.steps,
  });

  final String name;
  final String tagline;
  final List<String> steps;
}

GameGuide describeGameGuide(
  GameType gameType,
  AppLocalizations l10n,
) => switch (gameType) {
  GameType.buzzer => GameGuide(
    name: l10n.playBuzzerName,
    tagline: l10n.playBuzzerTagline,
    steps: [l10n.playBuzzerStep1, l10n.playBuzzerStep2, l10n.playBuzzerStep3],
  ),
  GameType.whoIsPlayer || GameType.career => GameGuide(
    name: l10n.playWhoIsPlayerName,
    tagline: l10n.playWhoIsPlayerTagline,
    steps: [
      l10n.playWhoIsPlayerStep1,
      l10n.playWhoIsPlayerStep2,
      l10n.playWhoIsPlayerStep3,
    ],
  ),
  GameType.grid => GameGuide(
    name: l10n.playGridName,
    tagline: l10n.playGridTagline,
    steps: [l10n.playGridStep1, l10n.playGridStep2, l10n.playGridStep3],
  ),
  GameType.vault => GameGuide(
    name: l10n.playVaultName,
    tagline: l10n.playVaultTagline,
    steps: [l10n.playVaultStep1, l10n.playVaultStep2, l10n.playVaultStep3],
  ),
  GameType.mines => GameGuide(
    name: l10n.playMinesName,
    tagline: l10n.playMinesTagline,
    steps: [l10n.playMinesStep1, l10n.playMinesStep2, l10n.playMinesStep3],
  ),
  GameType.auction => GameGuide(
    name: l10n.playAuctionName,
    tagline: l10n.playAuctionTagline,
    steps: [
      l10n.playAuctionStep1,
      l10n.playAuctionStep2,
      l10n.playAuctionStep3,
    ],
  ),
  GameType.hex => GameGuide(
    name: l10n.playHexName,
    tagline: l10n.playHexTagline,
    steps: [l10n.playHexStep1, l10n.playHexStep2, l10n.playHexStep3],
  ),
  GameType.lineup => GameGuide(
    name: l10n.playLineupName,
    tagline: l10n.playLineupTagline,
    steps: [l10n.playLineupStep1, l10n.playLineupStep2, l10n.playLineupStep3],
  ),
  GameType.oneTwo => GameGuide(
    name: l10n.playOneTwoName,
    tagline: l10n.playOneTwoTagline,
    steps: [l10n.playOneTwoStep1, l10n.playOneTwoStep2, l10n.playOneTwoStep3],
  ),
  GameType.bridge => GameGuide(
    name: l10n.playBridgeName,
    tagline: l10n.playBridgeTagline,
    steps: [l10n.playBridgeStep1, l10n.playBridgeStep2, l10n.playBridgeStep3],
  ),
  GameType.thread => GameGuide(
    name: l10n.playThreadName,
    tagline: l10n.playThreadTagline,
    steps: [l10n.playThreadStep1, l10n.playThreadStep2, l10n.playThreadStep3],
  ),
  GameType.highPress => GameGuide(
    name: l10n.playHighPressName,
    tagline: l10n.playHighPressTagline,
    steps: [
      l10n.playHighPressStep1,
      l10n.playHighPressStep2,
      l10n.playHighPressStep3,
    ],
  ),
  GameType.radar => GameGuide(
    name: l10n.playRadarName,
    tagline: l10n.playRadarTagline,
    steps: [l10n.playRadarStep1, l10n.playRadarStep2, l10n.playRadarStep3],
  ),
  GameType.exclusive => GameGuide(
    name: l10n.playExclusiveName,
    tagline: l10n.playExclusiveTagline,
    steps: [
      l10n.playExclusiveStep1,
      l10n.playExclusiveStep2,
      l10n.playExclusiveStep3,
    ],
  ),
  GameType.whoHolds => GameGuide(
    name: l10n.playWhoHoldsName,
    tagline: l10n.playWhoHoldsTagline,
    steps: [
      l10n.playWhoHoldsStep1,
      l10n.playWhoHoldsStep2,
      l10n.playWhoHoldsStep3,
    ],
  ),
  GameType.forged => GameGuide(
    name: l10n.playForgedName,
    tagline: l10n.playForgedTagline,
    steps: [l10n.playForgedStep1, l10n.playForgedStep2, l10n.playForgedStep3],
  ),
  GameType.siege => GameGuide(
    name: l10n.playSiegeName,
    tagline: l10n.playSiegeTagline,
    steps: [l10n.playSiegeStep1, l10n.playSiegeStep2, l10n.playSiegeStep3],
  ),
  GameType.imposter || GameType.unknown => GameGuide(
    name: l10n.playImposterName,
    tagline: l10n.playImposterTagline,
    steps: [
      l10n.playImposterStep1,
      l10n.playImposterStep2,
      l10n.playImposterStep3,
    ],
  ),
};

/// The seats as the short card label ("1v1") or the sheet's longer one.
String describeGameSeats(
  GameSeats seats,
  AppLocalizations l10n, {
  bool isLong = false,
}) => switch (seats) {
  GameSeats.duel => isLong ? l10n.playSeatsDuelLong : l10n.playSeatsDuel,
  GameSeats.twoOrMore =>
    isLong ? l10n.playSeatsTwoOrMoreLong : l10n.playSeatsTwoOrMore,
  GameSeats.threeOrMore =>
    isLong ? l10n.playSeatsThreeOrMoreLong : l10n.playSeatsThreeOrMore,
  GameSeats.fourOrMore =>
    isLong ? l10n.playSeatsFourOrMoreLong : l10n.playSeatsFourOrMore,
};

/// The icon of [gameType]: SVG [AppIcon] for games with a Lucide/canvas asset, stand-in
/// Material icon for older ones until the canvas icon set migration finishes (ADR-0030).
Widget buildGameIcon(
  GameType gameType, {
  required Color color,
  required double size,
}) {
  if (gameType == GameType.whoHolds) {
    return AppIcon(AppIcons.gameWhoHolds, color: color, size: size);
  }
  return Icon(_legacyGameIcon(gameType), color: color, size: size);
}

IconData _legacyGameIcon(GameType gameType) => switch (gameType) {
  GameType.buzzer => Icons.campaign_outlined,
  GameType.whoIsPlayer || GameType.career => Icons.person_search_outlined,
  GameType.grid || GameType.siege => Icons.grid_3x3_rounded,
  GameType.vault => Icons.lock_outline_rounded,
  GameType.mines => Icons.dangerous_outlined,
  GameType.auction => Icons.gavel_rounded,
  GameType.hex => Icons.hexagon_outlined,
  GameType.lineup => Icons.groups_2_outlined,
  GameType.oneTwo => Icons.swap_horiz_rounded,
  GameType.bridge => Icons.linear_scale_rounded,
  GameType.thread => Icons.timeline_rounded,
  GameType.highPress => Icons.layers_outlined,
  GameType.radar => Icons.radar_rounded,
  GameType.exclusive => Icons.groups_outlined,
  GameType.forged => Icons.find_in_page_outlined,
  GameType.whoHolds ||
  GameType.imposter ||
  GameType.unknown => Icons.theater_comedy_outlined,
};
