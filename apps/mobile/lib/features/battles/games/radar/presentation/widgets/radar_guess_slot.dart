import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The dashed slot under your readings (artboard `RadarHunt`): where the next name goes, with
/// the guesses left. A [notice] (a name the server did not take) takes its place until the next try.
class RadarGuessSlot extends StatelessWidget {
  const RadarGuessSlot({required this.guessesLeft, this.notice, super.key});

  final int guessesLeft;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = context.matchText.caption.copyWith(fontSize: 12);
    return CustomPaint(
      painter: _DashedRoundedBorder(),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        child: Semantics(
          liveRegion: true,
          child: notice != null
              ? Text(
                  notice!,
                  style: caption.copyWith(color: NightMatchColors.wrong),
                )
              : Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.radarNextNameLead} '),
                      TextSpan(
                        text: '$guessesLeft',
                        style: context.matchText.digits.copyWith(fontSize: 12),
                      ),
                      TextSpan(
                        text: ' ${l10n.radarGuessesLeftTail(guessesLeft)}',
                      ),
                    ],
                  ),
                  style: caption,
                ),
        ),
      ),
    );
  }
}

class _DashedRoundedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(10),
        ).deflate(0.75),
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = NightMatchColors.line;
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 10) {
        canvas.drawPath(metric.extractPath(at, at + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRoundedBorder oldDelegate) => false;
}
