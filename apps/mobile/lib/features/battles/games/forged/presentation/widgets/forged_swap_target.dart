import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';

/// A starter's row while you forge: it takes a bench player of the same line dropped on it, lights
/// up while one hovers, and is dimmed and closed while another line is open.
class ForgedSwapTarget extends StatelessWidget {
  const ForgedSwapTarget({
    required this.starter,
    required this.swap,
    required this.canSwap,
    required this.child,
    super.key,
  });

  final ForgedStarter starter;
  final ForgedBenchSwap? swap;

  /// False for the captain's own starter slot: his armband is forged, not his place.
  final bool canSwap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final swap = this.swap;
    if (swap == null) return child;
    final isOpen = canSwap && swap.isLineOpen(starter.line);
    final isDimmed = swap.openLine != null && !isOpen;
    return DragTarget<ForgedBenchPlayer>(
      onWillAcceptWithDetails: (details) =>
          canSwap && details.data.line == starter.line,
      onAcceptWithDetails: (details) =>
          swap.onSwap(starter.slotId, details.data),
      builder: (context, candidates, _) => IgnorePointer(
        ignoring: isDimmed,
        child: Opacity(
          opacity: isDimmed ? .32 : 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: candidates.isNotEmpty
                  ? NightMatchColors.accent.withValues(alpha: .14)
                  : null,
              border: Border.all(
                color:
                    candidates.isNotEmpty || (swap.openLine != null && isOpen)
                    ? NightMatchColors.accent.withValues(alpha: .6)
                    : NightMatchColors.chalk.withValues(alpha: 0),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
