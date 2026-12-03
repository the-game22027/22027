import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/match_details_world.dart';

/// Paints [MatchDetailsWorld] in a 390 × 844 design space scaled to the width.
class MatchDetailsWorldPainter extends CustomPainter {
  const MatchDetailsWorldPainter({
    required this.mode,
    required this.rightBeamColor,
    required this.leftBeamColor,
  });

  static const _designWidth = 390.0;
  static const _designHeight = 844.0;
  static const _stand = Color(0xFF0C1224);
  static const _pitchGlow = Color(0xFF0C4A3F);
  static const _lamp = Color(0xFFE8F0FF);
  static const _lampGlow = Color(0xE6C4DAFF);

  /// The two lamp banks sit under the back button; the beams start right under them.
  static const _lampTop = 106.0;
  static const _beamTop = _lampTop + 6;
  static const _lampSize = 6.0;
  static const _lampGap = 4.0;
  static const _lampCount = 5;
  static const _bankWidth =
      _lampCount * _lampSize + (_lampCount - 1) * _lampGap;
  static const _leftBankStart = 24.0;
  static const _rightBankStart = _designWidth - 24 - _bankWidth;

  final MatchDetailsWorldMode mode;
  final Color rightBeamColor;
  final Color leftBeamColor;

  double get _beam => switch (mode) {
    MatchDetailsWorldMode.beforeKickoff => 0.16,
    MatchDetailsWorldMode.live => 0.26,
    MatchDetailsWorldMode.finished => 0.10,
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = NightMatchColors.pitchNight,
    );
    final scale = size.width / _designWidth;
    canvas
      ..save()
      ..scale(scale);
    final height = _designHeight;

    final stand = Path()
      ..moveTo(-20, 300)
      ..quadraticBezierTo(195, 196, 410, 300)
      ..lineTo(410, 372)
      ..quadraticBezierTo(195, 276, -20, 372)
      ..close();
    canvas.drawPath(stand, Paint()..color = _stand);

    void beam(List<Offset> points, Color color, Alignment from, Alignment to) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: from,
            end: to,
            colors: [
              color.withValues(alpha: _beam),
              color.withValues(alpha: 0),
            ],
          ).createShader(path.getBounds()),
      );
    }

    beam(
      const [
        Offset(_rightBankStart, _beamTop),
        Offset(_rightBankStart + _bankWidth, _beamTop),
        Offset(250, 560),
        Offset(60, 560),
      ],
      rightBeamColor,
      Alignment.topRight,
      Alignment.bottomLeft,
    );
    beam(
      const [
        Offset(_leftBankStart, _beamTop),
        Offset(_leftBankStart + _bankWidth, _beamTop),
        Offset(330, 560),
        Offset(140, 560),
      ],
      leftBeamColor,
      Alignment.topLeft,
      Alignment.bottomRight,
    );

    _paintLampBank(canvas, _leftBankStart);
    _paintLampBank(canvas, _rightBankStart);

    final pitch = Path()
      ..addPolygon(const [
        Offset(-40, 844),
        Offset(76, 410),
        Offset(314, 410),
        Offset(430, 844),
      ], true);
    canvas.drawPath(
      pitch,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.5),
          radius: 0.9,
          colors: [
            _pitchGlow.withValues(
              alpha: mode == MatchDetailsWorldMode.live ? 0.65 : 0.45,
            ),
            _pitchGlow.withValues(alpha: 0),
          ],
        ).createShader(pitch.getBounds()),
    );
    final lines = Paint()
      ..color = NightMatchColors.faintLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas
      ..drawPath(pitch, lines)
      ..drawLine(const Offset(22, 640), const Offset(368, 640), lines)
      ..drawOval(
        Rect.fromCenter(center: const Offset(195, 640), width: 168, height: 56),
        lines,
      );

    final fade = Rect.fromLTRB(0, 420, _designWidth, height);
    canvas
      ..drawRect(
        fade,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.45],
            colors: [Color(0x00080D1C), NightMatchColors.pitchNight],
          ).createShader(fade),
      )
      ..restore();
    if (size.height > height * scale) {
      canvas.drawRect(
        Rect.fromLTRB(0, height * scale, size.width, size.height),
        Paint()..color = NightMatchColors.pitchNight,
      );
    }
  }

  /// Five floodlight lamps in a row, each a bright dot in a soft glow (`MidDetailsNextUpcoming`).
  void _paintLampBank(Canvas canvas, double start) {
    final glow = Paint()
      ..color = _lampGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final lamp = Paint()..color = _lamp;
    for (var index = 0; index < _lampCount; index++) {
      final center = Offset(
        start + _lampSize / 2 + index * (_lampSize + _lampGap),
        _lampTop + _lampSize / 2,
      );
      canvas
        ..drawCircle(center, _lampSize / 2 + 1, glow)
        ..drawCircle(center, _lampSize / 2, lamp);
    }
  }

  @override
  bool shouldRepaint(MatchDetailsWorldPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.rightBeamColor != rightBeamColor ||
      oldDelegate.leftBeamColor != leftBeamColor;
}
