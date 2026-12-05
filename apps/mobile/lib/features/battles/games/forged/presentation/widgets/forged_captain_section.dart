import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «الكابتن»: who wore the armband for each team (`HC`, `AC`).
class ForgedCaptainSection extends StatelessWidget {
  const ForgedCaptainSection({
    required this.card,
    required this.marks,
    required this.describe,
    super.key,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final String Function(ForgedSlotKind kind, String name) describe;

  @override
  Widget build(BuildContext context) {
    final caption = context.matchText.caption.copyWith(fontSize: 11);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocalizations.of(context).forgedCaptain,
          style: caption.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final team in ForgedTeam.values) ...[
              if (team == ForgedTeam.away) const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      team == ForgedTeam.home ? card.home.name : card.away.name,
                      style: caption,
                    ),
                    const SizedBox(height: 4),
                    ?marks.chipOf(
                      card,
                      ForgedCard.captainSlotIdOf(team),
                      describe: describe,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
