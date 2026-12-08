import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_scoreboard.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_summary.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/segment_results_card.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The final whistle (artboard `BattleEnd`): who won, a scoreboard with both players and the score
/// in segments, what it adds to the ranking, each segment's result, and another match. All of it
/// sits in the middle of the screen.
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
    final hasScore =
        ending == MyBattleEnding.won ||
        ending == MyBattleEnding.lost ||
        ending == MyBattleEnding.drawn;
    return Scaffold(
      body: PitchWorld(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
              child: ConstrainedBox(
                // Everything sits in the middle of the screen; it scrolls only when it is taller.
                constraints: BoxConstraints(
                  minHeight: box.maxHeight - 2 * MatchSpacing.large,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.battleEndKicker,
                      style: context.matchText.caption.copyWith(
                        fontSize: 13,
                        letterSpacing: .6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: MatchSpacing.tiny),
                    Text(
                      title,
                      style: context.matchText.headline.copyWith(
                        fontSize: 44,
                        color: color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: MatchSpacing.large),
                    if (hasScore)
                      BattleEndScoreboard(
                        battle: battle,
                        pointsLine: pointsLine,
                        hasPoints: points != null && points > 0,
                      ),
                    if (battle.segments.any(
                      (segment) => segment.results != null,
                    )) ...[
                      const SizedBox(height: MatchSpacing.large),
                      SegmentResultsCard(battle: battle),
                    ],
                    const SizedBox(height: MatchSpacing.extraLarge),
                    if (!battle.isRoomBattle) ...[
                      AccentButton(
                        label: l10n.battlePlayAgainButton,
                        onPressed: () => context.go(PlayPaths.searching),
                      ),
                      const SizedBox(height: MatchSpacing.small),
                    ],
                    TextButton(
                      onPressed: () => context.go(AppRoutes.play),
                      style: TextButton.styleFrom(
                        foregroundColor: NightMatchColors.muted,
                        minimumSize: const Size.fromHeight(
                          MatchSizes.touchTarget,
                        ),
                      ),
                      child: Text(
                        l10n.battleBackButton,
                        style: context.matchText.label.copyWith(
                          fontWeight: FontWeight.w600,
                          color: NightMatchColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
