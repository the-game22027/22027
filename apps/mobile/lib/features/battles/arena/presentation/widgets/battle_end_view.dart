import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_summary.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/final_score.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/segment_results_card.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The final whistle (artboard `BattleEnd`): who won, the score in segments, what it adds to the
/// ranking, each segment's result, and another match.
class BattleEndView extends StatelessWidget {
  const BattleEndView({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ending = findMyBattleEnding(battle);
    final (title, color) = switch (ending) {
      MyBattleEnding.won => (l10n.battleWonTitle, NightMatchColors.accent),
      MyBattleEnding.lost => (l10n.battleLostTitle, NightMatchColors.ink),
      MyBattleEnding.drawn => (l10n.battleDrawTitle, NightMatchColors.ink),
      MyBattleEnding.cancelled => (
        l10n.battleCancelledTitle,
        NightMatchColors.muted,
      ),
      MyBattleEnding.endedWhileAway => (
        l10n.battleEndedAwayTitle,
        NightMatchColors.muted,
      ),
    };
    final completion = battle.completion;
    final points = completion?.yourPoints;
    final pointsLine = switch (completion) {
      _ when points != null && points > 0 => l10n.battlePointsEarned(points),
      final done? when done.arePointsPending => l10n.battlePointsPending,
      _ => l10n.battleNoPointsHere,
    };
    return Scaffold(
      body: PitchWorld(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
            children: [
              const SizedBox(height: MatchSpacing.extraLarge),
              Text(
                l10n.battleEndKicker,
                style: context.matchText.caption.copyWith(fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: MatchSpacing.small),
              Text(
                title,
                style: context.matchText.headline.copyWith(
                  fontSize: 48,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
              if (ending == MyBattleEnding.won ||
                  ending == MyBattleEnding.lost ||
                  ending == MyBattleEnding.drawn) ...[
                const SizedBox(height: MatchSpacing.small),
                FinalScore(battle: battle),
                const SizedBox(height: MatchSpacing.medium),
                Center(
                  child: points != null && points > 0
                      ? Pill(
                          label: pointsLine,
                          color: NightMatchColors.onAccent,
                          background: NightMatchColors.accent,
                        )
                      : Pill(label: pointsLine),
                ),
              ],
              if (battle.segments.any(
                (segment) => segment.results != null,
              )) ...[
                const SizedBox(height: MatchSpacing.extraLarge),
                SegmentResultsCard(battle: battle),
              ],
              const SizedBox(height: MatchSpacing.extraLarge),
              if (!battle.isRoomBattle) ...[
                AccentButton(
                  label: l10n.battlePlayAgainButton,
                  onPressed: () => context.go(PlayPaths.searching),
                ),
                const SizedBox(height: MatchSpacing.medium),
              ],
              SecondaryButton(
                label: l10n.battleBackButton,
                onPressed: () => context.go(AppRoutes.play),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
