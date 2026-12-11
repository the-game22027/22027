import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_program.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_program_row.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «برنامج الماتش»: every game of this battle, then how many rounds that is in all.
class SegmentsCard extends StatelessWidget {
  const SegmentsCard({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lines = findMatchProgramLines(battle);
    return SolidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.battleMatchFoundProgramTitle,
            style: context.matchText.title,
          ),
          for (var index = 0; index < lines.length; index++) ...[
            const SizedBox(height: MatchSpacing.medium),
            MatchFoundProgramRow(line: lines[index], isFirstUp: index == 0),
          ],
          const SizedBox(height: MatchSpacing.medium),
          Text(
            l10n.battleMatchFoundTotalRounds(sumRoundsInMatchProgram(lines)),
            style: context.matchText.caption,
          ),
        ],
      ),
    );
  }
}
