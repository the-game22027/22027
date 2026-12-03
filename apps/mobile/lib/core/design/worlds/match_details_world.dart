import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// How bright the match details world is: before kickoff, while the match is live (lights up),
/// and after the final whistle (lights dimmed).
enum MatchDetailsWorldMode { beforeKickoff, live, finished }

/// The stadium behind the match details screen (`MidMatchDetailsWorld.dc.html`): a curved stand,
/// two light beams in the teams' colours (home from the right, away from the left, as the cards put
/// the home team on the right) and the pitch fading into the night. Drawn in a 390 × 844 space.
class MatchDetailsWorld extends StatelessWidget {
  const MatchDetailsWorld({
    required this.mode,
    this.homeColor = NightMatchColors.accent,
    this.awayColor = NightMatchColors.rival,
    super.key,
  });

  final MatchDetailsWorldMode mode;
  final Color homeColor;
  final Color awayColor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _MatchDetailsWorldPainter(
        mode: mode,
        homeColor: homeColor,
        awayColor: awayColor,
      ),
      child: const SizedBox.expand(),
    ),
  );
}

class _MatchDetailsWorldPainter extends CustomPainter {
  const _MatchDetailsWorldPainter({
    required this.mode,
    required this.homeColor,
    required this.awayColor,
  });

  static const _designWidth = 390.0;
  static const _designHeight = 844.0;
  static const _stand = Color(0xFF0C1224);
  static const _pitchGlow = Color(0xFF0C4A3F);

  final MatchDetailsWorldMode mode;
  final Color homeColor;
  final Color awayColor;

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
        Offset(330, 61),
        Offset(360, 61),
        Offset(250, 560),
        Offset(60, 560),
      ],
      homeColor,
      Alignment.topRight,
      Alignment.bottomLeft,
    );
    beam(
      const [
        Offset(30, 61),
        Offset(60, 61),
        Offset(330, 560),
        Offset(140, 560),
      ],
      awayColor,
      Alignment.topLeft,
      Alignment.bottomRight,
    );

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

  @override
  bool shouldRepaint(_MatchDetailsWorldPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.homeColor != homeColor ||
      oldDelegate.awayColor != awayColor;
}
