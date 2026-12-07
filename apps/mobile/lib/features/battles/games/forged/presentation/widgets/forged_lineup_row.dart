import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One line-up row: the line's name in a tag, the shirt number in a ring, the name, and the
/// captain's armband when the row has it.
class ForgedLineupRow extends StatelessWidget {
  const ForgedLineupRow({
    super.key,
    required this.lineLabel,
    required this.number,
    required this.name,
    required this.badge,
  });

  final String lineLabel;
  final int? number;
  final Widget name;
  final Widget? badge;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: 5),
    child: Row(
      children: [
        SizedBox(
          width: 54,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.chalk.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                lineLabel,
                textAlign: TextAlign.center,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: NightMatchColors.chalk.withValues(alpha: .35),
            ),
          ),
          child: Text(
            number == null ? '' : '$number',
            style: context.matchText.digits.copyWith(fontSize: 16, height: 1),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(child: name),
        if (badge case final badge?) ...[const SizedBox(width: 8), badge],
      ],
    ),
  );
}
