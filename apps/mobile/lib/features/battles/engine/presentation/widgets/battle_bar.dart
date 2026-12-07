import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart';

export 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart'
    show BattleBarSide;

/// The top of every battle screen (artboard `BattleBar`), one line: me on the start side in accent,
/// the opponent on the end side in orange, each an avatar with the name written under it and the
/// score beside it. The middle has the room for the way out, the game, the round and the segment
/// dots. It starts under the floodlight band.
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

  /// The way out of the battle, a round button beside the game's name in the middle; null when
  /// there is none (the battle is over).
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) => Padding(
    // Under the floodlight band, like every pushed screen: no player or score sits on a lamp.
    padding: EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.screenGutter,
      FloodlightSafeArea.topPaddingOf(context),
      MatchSpacing.screenGutter,
      MatchSpacing.small,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BattleBarSideView(side: me, color: NightMatchColors.accent, isMe: true),
        Expanded(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (onExit != null) ...[
                    BattleBarExitButton(onPressed: onExit!),
                    const SizedBox(width: MatchSpacing.small),
                  ],
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          gameName,
                          style: context.matchText.label.copyWith(
                            fontSize: 14,
                            height: 1.2,
                          ),
                        ),
                        Text(roundLabel, style: context.matchText.caption),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _SegmentDots(count: segmentCount, number: segmentNo),
            ],
          ),
        ),
        BattleBarSideView(
          side: rival,
          color: NightMatchColors.rival,
          isMe: false,
        ),
      ],
    ),
  );
}

class _SegmentDots extends StatelessWidget {
  const _SegmentDots({required this.count, required this.number});

  final int count;
  final int number;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var dot = 1; dot <= count; dot++)
        Container(
          width: 16,
          height: 4,
          margin: const EdgeInsetsDirectional.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: dot <= number
                ? NightMatchColors.accent
                : NightMatchColors.track,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
    ],
  );
}
