import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// One part of the final whistle that rises and fades in after [order] earlier parts (games UX
/// pass §10.3), so the screen builds up instead of appearing at once. At rest under reduced
/// motion.
class BattleEndEntrance extends StatefulWidget {
  const BattleEndEntrance({
    required this.order,
    required this.child,
    super.key,
  });

  final int order;
  final Widget child;

  static const stagger = Duration(milliseconds: 140);

  @override
  State<BattleEndEntrance> createState() => _BattleEndEntranceState();
}

class _BattleEndEntranceState extends State<BattleEndEntrance>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  Timer? _start;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_start != null || _controller.value > 0) return;
    if (isReducedMotionOn(context)) {
      _controller.value = 1;
      return;
    }
    _start = Timer(BattleEndEntrance.stagger * widget.order, () {
      if (mounted) unawaited(_controller.forward());
    });
  }

  @override
  void dispose() {
    _start?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final rise = Curves.easeOutCubic.transform(_controller.value);
      return Opacity(
        opacity: rise,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - rise)),
          child: child,
        ),
      );
    },
  );
}

/// Confetti in the two sides' colours falling from the top once, for a win (games UX pass
/// §10.3). The same pieces every time (a fixed seed). Nothing under reduced motion.
class BattleEndConfetti extends StatefulWidget {
  const BattleEndConfetti({super.key});

  static const duration = Duration(milliseconds: 2600);

  @override
  State<BattleEndConfetti> createState() => _BattleEndConfettiState();
}

class _BattleEndConfettiState extends State<BattleEndConfetti>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: BattleEndConfetti.duration,
  );
  final _pieces = _ConfettiPiece.scatter(70);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isReducedMotionOn(context) && !_controller.isAnimating) {
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      painter: _ConfettiPainter(_controller, _pieces),
      size: Size.infinite,
    ),
  );
}

class _ConfettiPiece {
  _ConfettiPiece(math.Random random)
    : startX = random.nextDouble(),
      drift = (random.nextDouble() - 0.5) * 0.3,
      delay = random.nextDouble() * 0.35,
      fall = 0.7 + random.nextDouble() * 0.5,
      spin = (random.nextDouble() - 0.5) * 14,
      width = 5 + random.nextDouble() * 5,
      color = _colors[random.nextInt(_colors.length)];

  static List<_ConfettiPiece> scatter(int count) {
    final random = math.Random(7);
    return [for (var i = 0; i < count; i++) _ConfettiPiece(random)];
  }

  static const _colors = [
    NightMatchColors.accent,
    NightMatchColors.rival,
    NightMatchColors.yellowCard,
    NightMatchColors.chalk,
  ];

  final double startX;
  final double drift;
  final double delay;
  final double fall;
  final double spin;
  final double width;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, this.pieces) : super(repaint: progress);

  final Animation<double> progress;
  final List<_ConfettiPiece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final paint = Paint();
    for (final piece in pieces) {
      final local = ((t - piece.delay) / (1 - piece.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final x = (piece.startX + piece.drift * local) * size.width;
      final y = -20 + local * local * piece.fall * size.height;
      paint.color = piece.color.withValues(alpha: 1 - local * local);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * local)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.width,
            height: piece.width * 0.45,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
