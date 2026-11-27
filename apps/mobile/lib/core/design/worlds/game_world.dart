import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/worlds/world_look.dart';

/// A game world behind a screen: [baseColor] fills it, and [paintLook] draws [look] on top.
/// When [look] or [presence] changes, the world blends into the new one instead of jumping;
/// with reduced motion on, the change is instant. Nothing moves between changes.
class GameWorld<T extends WorldLook<T>> extends StatelessWidget {
  const GameWorld({
    super.key,
    required this.look,
    required this.baseColor,
    required this.paintLook,
    this.presence = WorldPresence.full,
    this.child,
  });

  static const blendDuration = Duration(milliseconds: 450);

  final T look;
  final Color baseColor;
  final CustomPainter Function(T look) paintLook;
  final WorldPresence presence;

  /// The screen on top of the world.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.maybeDisableAnimationsOf(context) == true
        ? Duration.zero
        : blendDuration;
    final world = ColoredBox(
      color: baseColor,
      child: RepaintBoundary(
        child: AnimatedOpacity(
          opacity: presence.opacity,
          duration: duration,
          child: TweenAnimationBuilder<T>(
            tween: _LookTween<T>(end: look),
            duration: duration,
            curve: Curves.easeOutCubic,
            builder: (context, shownLook, _) =>
                CustomPaint(painter: paintLook(shownLook), size: Size.infinite),
          ),
        ),
      ),
    );
    if (child == null) return world;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(child: world),
        child!,
      ],
    );
  }
}

/// Blends two looks of one world. [begin] is null only before the first frame.
class _LookTween<T extends WorldLook<T>> extends Tween<T> {
  _LookTween({required T end}) : super(begin: end, end: end);

  @override
  T lerp(double t) => begin!.blendTowards(end!, t);
}
