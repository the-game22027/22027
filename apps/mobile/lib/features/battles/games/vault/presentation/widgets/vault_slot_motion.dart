import 'dart:async';

import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// A slot's number rolling up into place when it changes, like a combination lock (games UX
/// pass §12.1): a typed digit, a deleted one, or a leaked answer. At rest under reduced motion.
class VaultRollingNumber extends StatelessWidget {
  const VaultRollingNumber({
    required this.value,
    required this.style,
    super.key,
  });

  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: findMotionDuration(context, const Duration(milliseconds: 220)),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    transitionBuilder: (child, animation) => ClipRect(
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.6),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
    ),
    child: Directionality(
      key: ValueKey(value),
      textDirection: TextDirection.ltr,
      child: Text(value, style: style),
    ),
  );
}

/// The cursor after the digits of the slot being typed in, blinking; steady under reduced
/// motion.
class VaultBlinkingCursor extends StatefulWidget {
  const VaultBlinkingCursor({required this.height, super.key});

  final double height;

  @override
  State<VaultBlinkingCursor> createState() => _VaultBlinkingCursorState();
}

class _VaultBlinkingCursorState extends State<VaultBlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isReducedMotionOn(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        // On for the first half of each second, off for the second.
        Opacity(opacity: _controller.value < 0.5 ? 1 : 0, child: child),
    child: Container(
      width: 2.5,
      height: widget.height,
      decoration: BoxDecoration(
        color: NightMatchColors.accent,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}
