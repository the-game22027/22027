import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// Pull down to reload a page's data (PO, 2026-11-29): wrap the page's scrollable and give it
/// [AlwaysScrollableScrollPhysics], so a short list can be pulled too. The spinner starts under
/// the top bar through [edgeOffset], and stays [minimumSpinTime] at least.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final double edgeOffset;

  /// The spinner stays at least this long, so a fast answer still reads as "it reloaded" and
  /// not as a flicker (PO, 2026-11-30).
  static const minimumSpinTime = Duration(milliseconds: 900);

  Future<void> _refreshAtLeastAWhile() async {
    final minimum = Future<void>.delayed(minimumSpinTime);
    try {
      await onRefresh();
    } finally {
      await minimum;
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _refreshAtLeastAWhile,
    edgeOffset: edgeOffset,
    color: NightMatchColors.accent,
    backgroundColor: NightMatchColors.card,
    child: child,
  );
}
