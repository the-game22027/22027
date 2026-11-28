import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_feed_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Scrollable round answers feed (`MinesPlay.dc.html`, "اللي اتقال في الجولة").
class MinesFeedCard extends StatelessWidget {
  const MinesFeedCard({
    required this.saidAnswers,
    required this.explodedMines,
    required this.youParticipantId,
    required this.rivalName,
    super.key,
  });

  final List<MinesSaidAnswer> saidAnswers;
  final List<ExplodedMine> explodedMines;
  final String youParticipantId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = saidAnswers.reversed.toList(growable: false);

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.chalk.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.minesFeedTitle,
                style: context.matchText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                l10n.minesFeedNoRepeat,
                style: context.matchText.caption.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      l10n.minesFeedEmpty,
                      textAlign: TextAlign.center,
                      style: context.matchText.caption,
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) => MinesFeedRow(
                      item: items[index],
                      explodedMines: explodedMines,
                      youParticipantId: youParticipantId,
                      rivalName: rivalName,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
