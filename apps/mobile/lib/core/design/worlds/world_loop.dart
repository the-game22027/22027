import 'package:flutter/widgets.dart';

/// Drives a world that moves: [painterFor] gets a value that runs 0 to 1 and starts again every
/// [period], so a world drawn as a function of it loops without a seam. With reduced motion on,
/// the world stands still at one calm frame (PO, 2026-11-29: a main screen's background lives, but
/// never at the cost of the people who turn motion off).
class WorldLoop extends StatefulWidget {
  const WorldLoop({
    required this.painterFor,
    this.period = const Duration(seconds: 24),
    super.key,
  });

  final CustomPainter Function(Animation<double> loop) painterFor;
  final Duration period;

  @override
  State<WorldLoop> createState() => _WorldLoopState();
}

class _WorldLoopState extends State<WorldLoop>
    with SingleTickerProviderStateMixin {
  static const _calmFrame = 0.3;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) == true) {
      _controller
        ..stop()
        ..value = _calmFrame;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: widget.painterFor(_controller),
        size: Size.infinite,
      ),
    ),
  );
}
