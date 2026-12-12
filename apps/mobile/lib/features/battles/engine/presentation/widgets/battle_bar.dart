import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_centre.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_score.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/points_flight_scope.dart';

export 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart'
    show BattleBarSide;

/// Two-tier broadcast top bar for every 1v1 battle screen (`BattleBar.dc.html`):
/// - Tier 1: exit button on the start corner, centered game title + round label.
/// - Tier 2: a mirrored scoreboard, `[person 64][score 52][centre][score 52][person 64]`,
///   me on the start edge and the rival on the end edge.
class BattleBar extends StatelessWidget {
  const BattleBar({
    required this.me,
    required this.rival,
    required this.gameName,
    required this.roundLabel,
    required this.segmentCount,
    required this.segmentNo,
    this.onExit,
    super.key,
  });

  final BattleBarSide me;
  final BattleBarSide rival;
  final String gameName;
  final String roundLabel;
  final int segmentCount;

  /// 1-based: earlier segments show accent, later ones dim.
  final int segmentNo;

  /// Way out of the battle in the start corner; null when the battle is over.
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.screenGutter,
      FloodlightSafeArea.topPaddingOf(context),
      MatchSpacing.screenGutter,
      MatchSpacing.small,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SizedBox(
              width: BattleBarExitButton.size,
              child: onExit == null
                  ? null
                  : BattleBarExitButton(onPressed: onExit!),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MatchSpacing.small,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      gameName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.matchText.label.copyWith(
                        fontSize: 14,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      roundLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.matchText.caption,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: BattleBarExitButton.size),
          ],
        ),
        const SizedBox(height: MatchSpacing.small),
        // Frosted glass: the game's world shows through it, blurred (games UX pass §10.5).
        GlassEdge.frosted(
          borderRadius: BorderRadius.circular(MatchRadius.large),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium,
              vertical: MatchSpacing.small,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                BattleBarSideView(side: me, color: NightMatchColors.accent),
                _anchored(
                  me,
                  BattleBarScore(
                    score: me.score,
                    color: NightMatchColors.accent,
                  ),
                ),
                Expanded(
                  child: BattleBarCentre(
                    count: segmentCount,
                    number: segmentNo,
                  ),
                ),
                _anchored(
                  rival,
                  BattleBarScore(
                    score: rival.score,
                    color: NightMatchColors.rival,
                  ),
                ),
                BattleBarSideView(side: rival, color: NightMatchColors.rival),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// The score of [side] as the place its points fly to (games UX pass §10.1).
Widget _anchored(BattleBarSide side, Widget score) {
  final participantId = side.participantId;
  return participantId == null
      ? score
      : PointsFlightAnchor(participantId: participantId, child: score);
}
