import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';

/// The way a card or row answers a press: the app's normal Material ripple over its whole face,
/// as the side menu rows do (no custom colour or shape: PO, 2026-12-03). Put it INSIDE the card's decoration, around the card's
/// content: a ripple is painted on the nearest [Material] above, and a card's opaque fill drawn
/// over that [Material] would hide it. This widget brings its own [Material] for exactly that.
///
/// With no [onTap] it shows its child unchanged, so a card can be tappable only sometimes.
class PressableSurface extends StatelessWidget {
  const PressableSurface({
    required this.onTap,
    required this.child,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(MatchRadius.card),
    ),
    this.onLongPress,
    this.isCircle = false,
    super.key,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// The card's corners, so the ripple stops at the card's edge.
  final BorderRadiusGeometry borderRadius;

  /// A round button: the ripple is a circle, not a rounded rectangle.
  final bool isCircle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (onTap == null && onLongPress == null) return child;
    final corners = borderRadius.resolve(Directionality.of(context));
    final ink = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: isCircle ? null : corners,
        customBorder: isCircle ? const CircleBorder() : null,
        child: child,
      ),
    );
    return isCircle
        ? ClipOval(child: ink)
        : ClipRRect(borderRadius: corners, child: ink);
  }
}
