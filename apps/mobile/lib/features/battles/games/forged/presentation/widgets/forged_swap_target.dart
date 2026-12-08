import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';

/// A starter's row while you forge: it takes a bench player of the same line dropped on it, or
/// the captain's «C» of his side; it lights up while one hovers, and is dimmed and closed while
/// something it cannot take is picked.
class ForgedSwapTarget extends StatelessWidget {
  const ForgedSwapTarget({
    required this.starter,
    required this.swap,
    required this.child,
    super.key,
  });

  final ForgedStarter starter;
  final ForgedBenchSwap? swap;
  final Widget child;

  ForgedTeam get _side =>
      starter.slotId.startsWith('H') ? ForgedTeam.home : ForgedTeam.away;

  bool _takesBench(ForgedBenchSwap swap, String? line) =>
      !starter.isCaptain &&
      swap.armbandSide == null &&
      (line == null || line == starter.line);

  bool _takesArmband(ForgedTeam side) => !starter.isCaptain && side == _side;

  @override
  Widget build(BuildContext context) {
    final swap = this.swap;
    if (swap == null) return child;
    final armband = swap.armbandSide;
    final isOpen = armband != null
        ? _takesArmband(armband)
        : _takesBench(swap, swap.picked?.line ?? swap.startersLine);
    final isNarrowed = armband != null || swap.openLine != null;
    final isDimmed = isNarrowed && !isOpen;
    return DragTarget<Object>(
      onWillAcceptWithDetails: (details) => switch (details.data) {
        final ForgedBenchPlayer bench => _takesBench(swap, bench.line),
        final ForgedArmband band => _takesArmband(band.side),
        _ => false,
      },
      onAcceptWithDetails: (details) => switch (details.data) {
        final ForgedBenchPlayer bench => swap.onSwap(starter.slotId, bench),
        ForgedArmband() => swap.onMoveArmband(starter.slotId),
        _ => null,
      },
      builder: (context, candidates, _) {
        final isHovered = candidates.isNotEmpty;
        return IgnorePointer(
          ignoring: isDimmed,
          child: Opacity(
            opacity: isDimmed ? .32 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isHovered
                    ? NightMatchColors.accent.withValues(alpha: .14)
                    : null,
                border: Border.all(
                  color: isHovered || (isNarrowed && isOpen)
                      ? NightMatchColors.accent.withValues(alpha: .6)
                      : NightMatchColors.chalk.withValues(alpha: 0),
                ),
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
