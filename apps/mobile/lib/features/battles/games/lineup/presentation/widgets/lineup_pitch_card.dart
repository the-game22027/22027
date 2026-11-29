import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_painters.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';

/// The 11-slot formation pitch card (`LineupPlay.dc.html` `section aria-label="الملعب"`).
class LineupPitchCard extends StatelessWidget {
  const LineupPitchCard({required this.slots, this.height = 324, super.key});

  final List<LineupPitchSlotData> slots;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MatchRadius.large),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final positions = _computeFormationPositions(slots, size);
            return Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: LineupPitchMarkingsPainter()),
                ),
                for (var index = 0; index < slots.length; index++)
                  Positioned(
                    left: positions[index].dx - 43,
                    top: positions[index].dy - 20,
                    width: 86,
                    child: LineupPitchSlotNode(slot: slots[index]),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

List<Offset> _computeFormationPositions(
  List<LineupPitchSlotData> slots,
  Size size,
) {
  const lineOrder = ['FWD', 'MID', 'DEF', 'GK'];
  const lineYFactor = {'FWD': 0.13, 'MID': 0.37, 'DEF': 0.63, 'GK': 0.85};
  final byLine = <String, List<int>>{for (final line in lineOrder) line: []};
  for (var index = 0; index < slots.length; index++) {
    final key = slots[index].line.toUpperCase();
    (byLine[key] ?? byLine['MID']!).add(index);
  }
  final offsets = List<Offset>.filled(slots.length, Offset.zero);
  for (final line in lineOrder) {
    final indices = byLine[line]!;
    if (indices.isEmpty) continue;
    final count = indices.length;
    final baseY = size.height * lineYFactor[line]!;
    for (var pos = 0; pos < count; pos++) {
      final xFraction = count == 1 ? 0.5 : (0.12 + 0.76 * (pos / (count - 1)));
      final arch = count >= 3
          ? math.sin(math.pi * pos / (count - 1)) * 12
          : 0.0;
      final archOffset = line == 'FWD' ? -arch * 0.6 : arch;
      offsets[indices[pos]] = Offset(
        size.width * xFraction,
        baseY + archOffset,
      );
    }
  }
  return offsets;
}
