import 'dart:ui';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';

/// Each game's colour on its card and sheet (artboard `PlayHome`), taken from its world.
Color findGameAccentColor(GameType gameType) => switch (gameType) {
  GameType.buzzer => NightMatchColors.accent,
  GameType.whoIsPlayer || GameType.career => NightMatchColors.floodlight,
  GameType.grid => NightMatchColors.chalk,
  GameType.vault => const Color(0xFFC9D6E3),
  GameType.mines => NightMatchColors.wrong,
  GameType.auction => const Color(0xFFE8C15A),
  GameType.hex => NightMatchColors.rival,
  GameType.lineup => NightMatchColors.right,
  GameType.oneTwo => const Color(0xFF3FD0C9),
  GameType.bridge => const Color(0xFFFF8A3D),
  GameType.thread => const Color(0xFFFF7AB6),
  GameType.highPress => const Color(0xFFFF5E3A),
  GameType.radar => const Color(0xFF3DDC97),
  GameType.exclusive => const Color(0xFFFFD23F),
  GameType.whoHolds => NightMatchColors.accent,
  GameType.forged => NightMatchColors.wrong,
  GameType.siege => const Color(0xFFFF8C42),
  // Violet since the rebrand (artboard `GameArt`, 2026-12-05).
  GameType.imposter => const Color(0xFFB18CFF),
  GameType.unknown => const Color(0xFFC9D1C6),
};
