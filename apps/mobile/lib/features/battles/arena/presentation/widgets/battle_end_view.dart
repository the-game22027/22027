import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_motion.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_scoreboard.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_title.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_summary.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/segment_results_card.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The final whistle (artboard `BattleEnd`): who won, a scoreboard with both players and the score
/// in segments, what it adds to the ranking, each segment's result, and another match. All of it
/// sits in the middle of the screen. It builds up part by part, the title pops in, a win rains
/// confetti in the two sides' colours, and the scores count up (games UX pass §10.3).
class BattleEndView extends StatefulWidget {
  const BattleEndView({required this.battle, super.key});

  final BattleState battle;

  @override
  State<BattleEndView> createState() => _BattleEndViewState();
}

class _BattleEndViewState extends State<BattleEndView> {
  @override
  void initState() {
    super.initState();
    switch (findMyBattleEnding(widget.battle)) {
      case MyBattleEnding.won:
        playYesHaptic();
      case MyBattleEnding.lost:
        playThudHaptic();
      case _:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final battle = widget.battle;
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
        child: Stack(
          children: [
            _buildPage(context, battle, title, color, pointsLine, hasScore),
            if (ending == MyBattleEnding.won)
              const Positioned.fill(child: BattleEndConfetti()),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(
    BuildContext context,
    BattleState battle,
    String title,
    Color color,
    String pointsLine,
    bool hasScore,
  ) {
    final l10n = AppLocalizations.of(context);
    final points = battle.completion?.yourPoints;
    final isWin = findMyBattleEnding(battle) == MyBattleEnding.won;
    return SafeArea(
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
                BattleEndEntrance(
                  order: 0,
                  child: Text(
                    l10n.battleEndKicker,
                    style: context.matchText.caption.copyWith(
                      fontSize: 13,
                      letterSpacing: .6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: MatchSpacing.tiny),
                BattleEndTitle(title: title, color: color, isWin: isWin),
                const SizedBox(height: MatchSpacing.large),
                if (hasScore)
                  BattleEndEntrance(
                    order: 2,
                    child: BattleEndScoreboard(
                      battle: battle,
                      pointsLine: pointsLine,
                      hasPoints: points != null && points > 0,
                    ),
                  ),
                if (battle.segments.any(
                  (segment) => segment.results != null,
                )) ...[
                  const SizedBox(height: MatchSpacing.large),
                  BattleEndEntrance(
                    order: 3,
                    child: SegmentResultsCard(battle: battle),
                  ),
                ],
                const SizedBox(height: MatchSpacing.extraLarge),
                BattleEndEntrance(
                  order: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!battle.isRoomBattle) ...[
                        AccentButton(
                          label: l10n.battlePlayAgainButton,
                          onPressed: () => context.go(PlayPaths.searching),
                        ),
                        const SizedBox(height: MatchSpacing.small),
                      ],
                      SecondaryButton(
                        label: l10n.battleBackButton,
                        onPressed: () => context.go(AppRoutes.play),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
