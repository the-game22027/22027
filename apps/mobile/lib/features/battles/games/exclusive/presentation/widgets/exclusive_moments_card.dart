import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_room_summary.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The room's best moments (artboard `ExclusiveEnd`): the most clashed name and the best reader.
/// Hidden when nothing clashed and nobody read right.
class ExclusiveMomentsCard extends StatelessWidget {
  const ExclusiveMomentsCard({
    required this.summary,
    this.readerName,
    super.key,
  });

  final ExclusiveRoomSummary summary;
  final String? readerName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clashed = summary.mostClashedName;
    final readerId = summary.bestReaderId;
    if (clashed == null && readerId == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12),
      child: SolidCard(
        radius: 14,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.exclusiveMomentsTitle,
              style: context.matchText.label.copyWith(
                fontSize: 12,
                color: NightMatchColors.accent,
              ),
            ),
            const SizedBox(height: 6),
            if (clashed != null)
              Text(
                l10n.exclusiveMomentClash(clashed, summary.mostClashedCount),
                style: context.matchText.body.copyWith(fontSize: 13),
              ),
            if (readerId != null && readerName != null)
              Text(
                l10n.exclusiveMomentReader(
                  readerName!,
                  summary.readHitsByParticipant[readerId] ?? 0,
                ),
                style: context.matchText.body.copyWith(fontSize: 13),
              ),
          ],
        ),
      ),
    );
  }
}
