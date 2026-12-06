import 'package:flutter/painting.dart';

import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';

/// A game's logo (the "أسامي الألعاب" sheet, 2026-12-05): one English word, drawn in a typeface of
/// its own. The name the app writes in sentences is in the ARB files.
class GameBrand {
  const GameBrand(
    this.wordmark,
    this.fontFamily, {
    this.color = NightMatchColors.ink,
    this.fontWeight = FontWeight.w400,
    this.size = 58,
    this.skew = 0,
    this.tilt = 0,
    this.isStamped = false,
    this.shadows = const [],
  });

  final String wordmark;
  final String fontFamily;
  final Color color;
  final FontWeight fontWeight;

  /// The type size on a stage 210 high; a stage scales it with its own height.
  final double size;

  /// The slant in radians; negative leans forward.
  final double skew;

  /// The turn in radians.
  final double tilt;

  /// Framed like an ink stamp.
  final bool isStamped;
  final List<Shadow> shadows;
}

GameBrand findGameBrand(GameType gameType) {
  final accent = findGameAccentColor(gameType);
  return switch (gameType) {
    GameType.buzzer => GameBrand(
      'BUZZ',
      'Bungee',
      color: accent,
      skew: -0.17,
      shadows: [
        Shadow(
          color: accent.withValues(alpha: 0.18),
          offset: const Offset(6, 0),
        ),
        Shadow(
          color: accent.withValues(alpha: 0.08),
          offset: const Offset(12, 0),
        ),
      ],
    ),
    GameType.whoIsPlayer => const GameBrand(
      'MYSTERY',
      'BlackOpsOne',
      color: NightMatchColors.wrong,
      size: 46,
      tilt: -0.087,
      isStamped: true,
    ),
    GameType.grid => const GameBrand('GRID', 'RubikMonoOne'),
    GameType.mines => const GameBrand('TRAP', 'SairaStencilOne'),
    GameType.auction => GameBrand(
      'ALL IN',
      'AbrilFatface',
      color: accent,
      shadows: const [
        Shadow(color: Color(0xFF6E5310), offset: Offset(0, 3)),
        Shadow(color: Color(0x80000000), offset: Offset(0, 6)),
      ],
    ),
    GameType.vault => const GameBrand(
      'VAULT',
      'VT323',
      color: NightMatchColors.right,
      size: 80,
      shadows: [Shadow(color: Color(0x662EF2A6), blurRadius: 18)],
    ),
    GameType.hex => GameBrand('HEX', 'RussoOne', color: accent, skew: -0.14),
    GameType.lineup => const GameBrand('FAKE XI', 'Anton', size: 64),
    GameType.oneTwo => const GameBrand('ONE-TWO', 'Righteous', size: 54),
    GameType.thread => const GameBrand('THREAD', 'ArchivoBlack'),
    GameType.imposter => GameBrand(
      'IMPOSTER',
      'BungeeOutline',
      color: accent,
      size: 50,
    ),
    GameType.highPress => const GameBrand(
      'PRESS',
      'BebasNeue',
      size: 66,
      shadows: [
        Shadow(color: NightMatchColors.wrong, offset: Offset(4, 4)),
        Shadow(color: Color(0x73FF4D6A), offset: Offset(8, 8)),
        Shadow(color: Color(0x33FF4D6A), offset: Offset(12, 12)),
      ],
    ),
    GameType.radar => const GameBrand(
      'RADAR',
      'Orbitron',
      fontWeight: FontWeight.w800,
      size: 54,
    ),
    GameType.exclusive => const GameBrand('SOLO', 'Monoton'),
    GameType.bridge => const GameBrand('BRIDGE', 'ArchivoBlack'),
    GameType.whoHolds => const GameBrand('UNDERCOVER', 'AlfaSlabOne', size: 50),
    GameType.siege => GameBrand(
      'SIEGE',
      'Cinzel',
      color: accent,
      fontWeight: FontWeight.w900,
    ),
    GameType.forged => const GameBrand(
      'BLUFF',
      'BlackOpsOne',
      color: NightMatchColors.wrong,
      size: 54,
      tilt: 0.07,
      isStamped: true,
    ),
    GameType.career => const GameBrand('CAREER', 'ArchivoBlack'),
    GameType.unknown => const GameBrand('GAME', 'ArchivoBlack'),
  };
}
