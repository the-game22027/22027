import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «الكابتن»: who wore the armband for the shown team (`HC`, `AC`), on one line.
class ForgedCaptainSection extends StatelessWidget {
  const ForgedCaptainSection({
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
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        AppLocalizations.of(context).forgedCaptain,
        style: context.matchText.caption.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child:
              marks.chipOf(
                card,
                ForgedCard.captainSlotIdOf(team),
                describe: describe,
                isCompact: true,
              ) ??
              const SizedBox.shrink(),
        ),
      ),
    ],
  );
}
