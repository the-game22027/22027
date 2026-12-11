import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// One ring of light that leaves [child]'s edge and fades as it grows [spread] further out: a
/// press of the buzzer, the buzz won (a shockwave across the studio), a right answer's card. It
/// plays each time [trigger] changes to a new non-null value, and once when [child] first shows
/// if [playsOnFirstShow]. It takes no space and draws nothing at rest or under reduced motion.
class PulseRing extends StatefulWidget {
  const PulseRing({
    required this.child,
    required this.color,
    this.trigger,
    this.playsOnFirstShow = false,
    this.spread = 32,
    this.strokeWidth = 3,
    this.cornerRadius,
    this.duration = const Duration(milliseconds: 600),
    super.key,
  });

  final Widget child;
  final Color color;
  final Object? trigger;
  final bool playsOnFirstShow;
  final double spread;
  final double strokeWidth;

  /// Null for a circle around [child]; else a rounded rectangle with these corners.
  final double? cornerRadius;
  final Duration duration;

  @override
  State<PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (widget.playsOnFirstShow) _playUnlessMotionIsReduced();
  }

  @override
  void didUpdateWidget(PulseRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != null && widget.trigger != oldWidget.trigger) {
      _playUnlessMotionIsReduced();
    }
  }

  void _playUnlessMotionIsReduced() {
    if (!isReducedMotionOn(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RingPainter(
      progress: _controller,
      color: widget.color,
      spread: widget.spread,
      strokeWidth: widget.strokeWidth,
      cornerRadius: widget.cornerRadius,
    ),
    child: widget.child,
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.spread,
    required this.strokeWidth,
    required this.cornerRadius,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final double spread;
  final double strokeWidth;
  final double? cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final value = progress.value;
    if (value <= 0 || value >= 1) return;
    final grown = Curves.easeOutCubic.transform(value) * spread;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * (1 - value * 0.6)
      ..color = color.withValues(alpha: 0.85 * (1 - value));
    final bounds = (Offset.zero & size).inflate(grown);
    final corners = cornerRadius;
    if (corners == null) {
      canvas.drawCircle(bounds.center, bounds.shortestSide / 2, paint);
    } else {
      final radius = Radius.circular(corners + grown);
      canvas.drawRRect(RRect.fromRectAndRadius(bounds, radius), paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.spread != spread ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.cornerRadius != cornerRadius;
}
