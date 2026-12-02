import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart';

export 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart'
    show BattleBarSide;

/// The top of every battle screen (artboard `BattleBar`): me on the start side in accent, the
/// opponent on the end side in orange, the game, the round and the segment dots in the middle. It
/// starts under the floodlight band.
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

  /// The way out of the battle, a small icon beside the game's name; null when there is none
  /// (the battle is over).
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) => Padding(
    // Under the floodlight band, like every pushed screen: no player or score sits on a lamp.
    padding: EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.screenGutter,
      FloodlightSafeArea.topPaddingOf(context),
      MatchSpacing.screenGutter,
      MatchSpacing.medium,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: BattleBarSideView(
            side: me,
            color: NightMatchColors.accent,
            isMe: true,
          ),
        ),
        Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  gameName,
                  style: context.matchText.label.copyWith(fontSize: 13),
                ),
                if (onExit != null) ...[
                  const SizedBox(width: 6),
                  BattleBarExitButton(onPressed: onExit!),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(roundLabel, style: context.matchText.caption),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var number = 1; number <= segmentCount; number++)
                  Container(
                    width: 16,
                    height: 4,
                    margin: const EdgeInsetsDirectional.symmetric(
                      horizontal: 2,
                    ),
                    decoration: BoxDecoration(
                      color: number <= segmentNo
                          ? NightMatchColors.accent
                          : NightMatchColors.track,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Expanded(
          child: BattleBarSideView(
            side: rival,
            color: NightMatchColors.rival,
            isMe: false,
          ),
        ),
      ],
    ),
  );
}
