import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/backdrop_brush.dart';
import 'package:the_game/core/design/games/backdrops_board.dart';
import 'package:the_game/core/design/games/backdrops_pitch.dart';
import 'package:the_game/core/design/games/backdrops_stage.dart';
import 'package:the_game/core/models/game_type.dart';

/// The drawing behind a game's wordmark, from the game's own world. It fills its box.
class GameBackdrop extends StatelessWidget {
  const GameBackdrop({required this.gameType, super.key});

  final GameType gameType;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(
      child: CustomPaint(
        painter: _GameBackdropPainter(gameType),
        size: Size.infinite,
      ),
    ),
  );
}

class _GameBackdropPainter extends CustomPainter {
  const _GameBackdropPainter(this.gameType);

  final GameType gameType;

  static const _stageHeight = 210.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / _stageHeight;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale);
    final brush = BackdropBrush(canvas, size.width / scale);
    final tint = findGameAccentColor(gameType);
    switch (gameType) {
      case GameType.buzzer:
        brush.paintBuzzer(tint);
      // BLUFF borrows MYSTERY's backdrop until its own is drawn (MYSTERY is off, DEC-98).
      case GameType.whoIsPlayer || GameType.career || GameType.forged:
        brush.paintMystery();
      case GameType.grid:
        brush.paintGrid();
      case GameType.mines:
        brush.paintTrap();
      case GameType.auction:
        brush.paintAllIn(tint);
      case GameType.vault:
        brush.paintVault();
      case GameType.hex:
        brush.paintHex(tint);
      case GameType.lineup:
        brush.paintFakeXi();
      case GameType.oneTwo:
        brush.paintOneTwo(tint);
      case GameType.thread:
        brush.paintThread(tint);
      case GameType.imposter:
        brush.paintSus();
      case GameType.highPress:
        brush.paintPress();
      case GameType.radar:
        brush.paintRadar(tint);
      case GameType.exclusive:
        brush.paintSolo(tint);
      case GameType.bridge:
        brush.paintBridge(tint);
      case GameType.whoHolds:
        brush.paintUndercover(tint);
      case GameType.siege:
        brush.paintSiege(tint);
      case GameType.unknown:
        break;
    }
  }

  @override
  bool shouldRepaint(_GameBackdropPainter old) => old.gameType != gameType;
}
