import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_painters.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';

/// The 11-slot formation pitch card (`LineupPlay.dc.html` `section aria-label="الملعب"`). A
/// null [height] fills the room its parent gives it, so the page needs no scrolling.
class LineupPitchCard extends StatelessWidget {
  const LineupPitchCard({required this.slots, this.height = 324, super.key});

  /// The least height the formation reads well at: four lines of players, each one 58 high, that do not touch.
  static const minHeight = 265.0;

  final List<LineupPitchSlotData> slots;
  final double? height;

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

// A player's node is its 40-wide circle and a one-line name under it: 58 high, the circle's centre
// 20 from the top. The four lines are spread so the first node starts [_edge] from the top and the
// last ends [_edge] from the bottom, whatever the height: nothing is ever clipped.
const _nodeHeight = 58.0;
const _circleRadius = 20.0;
const _edge = 6.0;

List<Offset> _computeFormationPositions(
  List<LineupPitchSlotData> slots,
  Size size,
) {
  const lineOrder = ['FWD', 'MID', 'DEF', 'GK'];
  final firstCentre = _edge + _circleRadius;
  final lastCentre = size.height - _edge - _nodeHeight + _circleRadius;
  final byLine = <String, List<int>>{for (final line in lineOrder) line: []};
  for (var index = 0; index < slots.length; index++) {
    final key = slots[index].line.toUpperCase();
    (byLine[key] ?? byLine['MID']!).add(index);
  }
  final offsets = List<Offset>.filled(slots.length, Offset.zero);
  for (final (lineIndex, line) in lineOrder.indexed) {
    final indices = byLine[line]!;
    if (indices.isEmpty) continue;
    final count = indices.length;
    final baseY =
        firstCentre +
        (lastCentre - firstCentre) * lineIndex / (lineOrder.length - 1);
    for (var pos = 0; pos < count; pos++) {
      final xFraction = count == 1 ? 0.5 : (0.12 + 0.76 * (pos / (count - 1)));
      final arch = count >= 3 ? math.sin(math.pi * pos / (count - 1)) * 6 : 0.0;
      final archOffset = line == 'FWD' ? -arch * 0.6 : arch;
      offsets[indices[pos]] = Offset(
        size.width * xFraction,
        baseY + archOffset,
      );
    }
  }
  return offsets;
}
