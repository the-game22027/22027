import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_summary.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Each finished segment with its game and whether I won it (artboard `BattleEnd`).
class SegmentResultsCard extends StatelessWidget {
  const SegmentResultsCard({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SolidCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: MatchSpacing.small,
      ),
      child: Column(
        children: [
          for (final segment in battle.segments)
            if (findMySegmentResult(battle, segment) case final result?)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: MatchSpacing.medium,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: NightMatchColors.raisedHigh,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${segment.segmentNo}',
                        style: context.matchText.digits.copyWith(
                          fontSize: 14,
                          color: NightMatchColors.muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: MatchSpacing.medium),
                    Expanded(
                      child: Text(
                        describeGameGuide(segment.gameType, l10n).name,
                        style: context.matchText.label.copyWith(fontSize: 15),
                      ),
                    ),
                    switch (result) {
                      _ when result.isTie => Pill(
                        label: l10n.battleSegmentDrawn,
                      ),
                      _ when result.didWin => Pill(
                        label: l10n.battleSegmentWon,
                        color: NightMatchColors.right,
                        dotColor: NightMatchColors.right,
                      ),
                      _ => Pill(
                        label: l10n.battleSegmentLost,
                        color: NightMatchColors.wrong,
                        dotColor: NightMatchColors.wrong,
                      ),
                    },
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
