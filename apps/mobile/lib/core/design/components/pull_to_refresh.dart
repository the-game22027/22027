import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// Pull down to reload a page's data (PO, 2026-11-29): wrap the page's scrollable and give it
/// [AlwaysScrollableScrollPhysics], so a short list can be pulled too. The spinner starts under
/// the top bar through [edgeOffset].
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

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    edgeOffset: edgeOffset,
    color: NightMatchColors.amber,
    backgroundColor: NightMatchColors.card,
    child: child,
  );
}
