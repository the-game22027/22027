import 'package:flutter/material.dart';

/// Opens the side menu on a swipe from anywhere over the tabs (PO, 2026-12-03), toward the middle
/// of the screen from the menu's own side: leftwards when the menu is on the right (English),
/// rightwards when it is on the left (Arabic). The scaffold's edge strip stays for a drag that
/// follows the finger; this is the quick flick that needs no aim.
///
/// Put it inside the scaffold's body, above the tabs and below the nav bar, which keeps its own
/// slide. Nothing in the tabs scrolls sideways, so it never competes with a list.
class SwipeToOpenMenu extends StatefulWidget {
  const SwipeToOpenMenu({required this.child, super.key});

  final Widget child;

  /// A slow drag must cover this much; a fast flick needs less.
  static const minDistance = 64.0;
  static const minFlickSpeed = 400.0;

  @override
  State<SwipeToOpenMenu> createState() => _SwipeToOpenMenuState();
}

class _SwipeToOpenMenuState extends State<SwipeToOpenMenu> {
  double _travel = 0;

  /// +1 when opening means moving right (menu on the left), −1 when it means moving left.
  double get _openingDirection =>
      Directionality.of(context) == TextDirection.rtl ? 1 : -1;

  void _openIfSwipedTowardTheMenu(DragEndDetails details) {
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold == null || scaffold.isEndDrawerOpen) return;
    final distance = _travel * _openingDirection;
    final speed = details.velocity.pixelsPerSecond.dx * _openingDirection;
    final isTowardTheMenu = distance > 0 && speed >= 0;
    final isLongEnough =
        distance >= SwipeToOpenMenu.minDistance ||
        speed >= SwipeToOpenMenu.minFlickSpeed;
    if (isTowardTheMenu && isLongEnough) scaffold.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onHorizontalDragStart: (_) => _travel = 0,
    onHorizontalDragUpdate: (details) => _travel += details.delta.dx,
    onHorizontalDragEnd: _openIfSwipedTowardTheMenu,
    child: widget.child,
  );
}
