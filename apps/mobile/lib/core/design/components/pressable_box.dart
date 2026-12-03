import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';

/// A decorated box that answers a press with a ripple over its whole face: what a `Container`
/// with a `decoration` becomes when it is tappable. The ripple sits above the decoration's fill,
/// and stops at its rounded corners.
class PressableBox extends StatelessWidget {
  const PressableBox({
    required this.decoration,
    required this.onTap,
    required this.child,
    this.padding,
    this.constraints,
    this.width,
    this.height,
    this.alignment,
    this.onLongPress,
    super.key,
  });

  final BoxDecoration decoration;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The same order a `Container` builds in: align, pad, decorate, constrain.
    var content = alignment == null
        ? child
        : Align(alignment: alignment!, child: child);
    // A `Container` also pads by the border's width; a bare `DecoratedBox` does not.
    final inset = padding == null
        ? decoration.padding
        : padding!.add(decoration.padding);
    if (inset != EdgeInsets.zero) {
      content = Padding(padding: inset, child: content);
    }
    final sized = width == null && height == null
        ? constraints
        : constraints?.tighten(width: width, height: height) ??
              BoxConstraints.tightFor(width: width, height: height);
    return ConstrainedBox(
      constraints: sized ?? const BoxConstraints(),
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          child: PressableSurface(
            onTap: onTap,
            onLongPress: onLongPress,
            isCircle: decoration.shape == BoxShape.circle,
            borderRadius: decoration.borderRadius ?? BorderRadius.zero,
            child: content,
          ),
        ),
      ),
    );
  }
}
