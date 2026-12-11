import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The middle of the scoreboard. Two or more segments are dots; a single segment is a
/// faint vertical rule, so one dot never reads as a minus between the scores.
class BattleBarCentre extends StatelessWidget {
  const BattleBarCentre({super.key, required this.count, required this.number});

  final int count;

  /// 1-based index of the segment being played.
  final int number;

  @override
  Widget build(BuildContext context) {
    final Widget marks = count < 2
        ? const BattleBarSegmentDivider()
        : _SegmentMarks(count: count, number: number);
    return Align(
      alignment: Alignment.center,
      heightFactor: 1,
      child: _ScaleDownToWidth(child: marks),
    );
  }
}

class _SegmentMarks extends StatelessWidget {
  const _SegmentMarks({required this.count, required this.number});

  final int count;
  final int number;

  /// Space between dots. Wide enough that a row of dots never reads as a dash.
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var dot = 1; dot <= count; dot++) ...[
        if (dot > 1) const SizedBox(width: _gap),
        BattleBarSegmentDot(isCurrent: dot == number, isReached: dot <= number),
      ],
    ],
  );
}

/// One segment: a round dot, larger for the one being played. Never a wide pill, which would
/// read as a minus between the two scores.
class BattleBarSegmentDot extends StatelessWidget {
  const BattleBarSegmentDot({
    super.key,
    required this.isCurrent,
    required this.isReached,
  });

  final bool isCurrent;
  final bool isReached;

  static const span = 6.0;
  static const currentSpan = 9.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: isReached ? NightMatchColors.accent : NightMatchColors.track,
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(dimension: isCurrent ? currentSpan : span),
  );
}

/// Stands in for the dots when the battle has a single segment.
class BattleBarSegmentDivider extends StatelessWidget {
  const BattleBarSegmentDivider({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 1,
    height: 20,
    child: ColoredBox(color: NightMatchColors.faintLine),
  );
}

/// Lays its child out at its natural width, then scales it down so a long run of dots
/// stays inside the centre zone instead of overflowing the scoreboard.
class _ScaleDownToWidth extends SingleChildRenderObjectWidget {
  const _ScaleDownToWidth({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScaleDownToWidth();
}

class _RenderScaleDownToWidth extends RenderProxyBox {
  double _scale = 1;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(const BoxConstraints(), parentUsesSize: true);
    final childSize = child.size;
    final maxWidth = constraints.maxWidth;
    _scale =
        maxWidth.isFinite && childSize.width > maxWidth && childSize.width > 0
        ? maxWidth / childSize.width
        : 1;
    size = constraints.constrain(
      Size(childSize.width * _scale, childSize.height * _scale),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_scale == 1) {
      context.paintChild(child, offset);
      return;
    }
    context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.diagonal3Values(_scale, _scale, 1),
      (context, offset) => context.paintChild(child, offset),
    );
  }
}
