import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_pitch_player.dart';

const _linesFromAttack = ['FWD', 'MID', 'DEF', 'GK'];

/// A side's eleven on a pitch, attack at the top and the keeper at the bottom, each with his
/// shirt number. It takes the height it is given, so the whole card fits one screen.
class ForgedPitchView extends StatelessWidget {
  const ForgedPitchView({
    required this.card,
    required this.marks,
    required this.describe,
    required this.team,
    super.key,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final String Function(ForgedSlotKind kind, String name) describe;
  final ForgedTeam team;

  @override
  Widget build(BuildContext context) {
    final starters = card.lineupOf(team).starters;
    final rows = <List<ForgedStarter>>[];
    for (final line in _linesFromAttack) {
      final onLine = [
        for (final starter in starters)
          if (starter.line == line) starter,
      ];
      // A crowded line (bad data) is split so every name keeps room.
      for (var start = 0; start < onLine.length; start += 5) {
        rows.add(onLine.sublist(start, math.min(start + 5, onLine.length)));
      }
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.right.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: NightMatchColors.chalk.withValues(alpha: .12),
        ),
      ),
      child: CustomPaint(
        painter: const _PitchLinesPainter(),
        child: LayoutBuilder(
          builder: (context, box) {
            final rowHeight = box.maxHeight / (rows.isEmpty ? 1 : rows.length);
            final circle = (rowHeight * .5).clamp(22.0, 40.0);
            return Column(
              children: [
                for (final row in rows)
                  SizedBox(
                    height: rowHeight,
                    child: Row(
                      children: [
                        for (final starter in row)
                          Expanded(
                            child: Center(child: _playerOf(starter, circle)),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _playerOf(ForgedStarter starter, double circle) {
    final slotId = starter.slotId;
    final name = marks.nameOn(card, slotId)?.name ?? starter.player.name;
    return ForgedPitchPlayer(
      name: name,
      number: starter.shirtNumber,
      semanticLabel: describe(ForgedSlotKind.starter, name),
      circleSize: circle,
      look: marks.lookOf(slotId),
      truth: slotId == marks.forgedSlotId ? marks.forgedTruth?.name : null,
      hasRing: slotId == marks.ringSlotId,
      isCaptain: starter.isCaptain,
      onTap: marks.tapOf(slotId),
    );
  }
}

class _PitchLinesPainter extends CustomPainter {
  const _PitchLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = NightMatchColors.chalk.withValues(alpha: .10);
    final mid = size.height / 2;
    final box = size.width * .5;
    canvas
      ..drawLine(Offset(0, mid), Offset(size.width, mid), paint)
      ..drawCircle(Offset(size.width / 2, mid), size.width * .12, paint)
      ..drawRect(
        Rect.fromLTWH((size.width - box) / 2, 0, box, size.height * .14),
        paint,
      )
      ..drawRect(
        Rect.fromLTWH(
          (size.width - box) / 2,
          size.height * .86,
          box,
          size.height * .14,
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
