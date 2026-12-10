import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart';

export 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart'
    show BattleBarSide;

/// Two-tier broadcast top bar for every 1v1 battle screen (`BattleBar.dc.html`):
/// - Tier 1: exit button on the start corner, centered game title + round label.
/// - Tier 2: scoreboard capsule with me on the start edge, segment progress dots centered,
///   and the opponent on the end edge.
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
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium,
            vertical: MatchSpacing.small,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.large),
            border: Border.all(color: NightMatchColors.faintLine),
            boxShadow: [
              BoxShadow(
                color: NightMatchColors.pitchNight.withValues(alpha: 0.36),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              BattleBarSideView(
                side: me,
                color: NightMatchColors.accent,
                isMe: true,
              ),
              Expanded(
                child: Center(
                  child: _SegmentDots(count: segmentCount, number: segmentNo),
                ),
              ),
              BattleBarSideView(
                side: rival,
                color: NightMatchColors.rival,
                isMe: false,
              ),
            ],
          ),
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
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var dot = 1; dot <= count; dot++)
        Container(
          width: 12,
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
