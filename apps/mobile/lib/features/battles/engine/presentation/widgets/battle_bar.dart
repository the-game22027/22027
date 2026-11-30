import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One side of the top bar: a player, their score, and whether they are a bot.
class BattleBarSide {
  const BattleBarSide({
    required this.initials,
    required this.name,
    required this.score,
    this.isBot = false,
  });

  final String initials;
  final String name;
  final int score;
  final bool isBot;
}

/// The top of every battle screen (artboard `BattleBar`): me on the start side in amber, the
/// opponent on the end side in blue, the game, the round and the segment dots in the middle. It
/// starts under the floodlight band.
class BattleBar extends StatelessWidget {
  const BattleBar({
    required this.me,
    required this.rival,
    required this.gameName,
    required this.roundLabel,
    required this.segmentCount,
    required this.segmentNo,
    super.key,
  });

  final BattleBarSide me;
  final BattleBarSide rival;
  final String gameName;
  final String roundLabel;
  final int segmentCount;

  /// 1-based: earlier segments show amber, later ones dim.
  final int segmentNo;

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
          child: _Side(side: me, color: NightMatchColors.amber, isMe: true),
        ),
        Column(
          children: [
            Text(
              gameName,
              style: context.matchText.label.copyWith(fontSize: 13),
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
                          ? NightMatchColors.amber
                          : NightMatchColors.track,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Expanded(
          child: _Side(side: rival, color: NightMatchColors.rival, isMe: false),
        ),
      ],
    ),
  );
}

class _Side extends StatelessWidget {
  const _Side({required this.side, required this.color, required this.isMe});

  final BattleBarSide side;
  final Color color;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: NightMatchColors.raisedHigh,
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Text(
        side.initials,
        style: context.matchText.caption.copyWith(color: color),
      ),
    );
    final texts = Column(
      crossAxisAlignment: isMe
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (side.isBot) ...[
              _BotBadge(label: AppLocalizations.of(context).battleBotBadge),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                side.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.caption.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        Text(
          '${side.score}',
          style: context.matchText.digits.copyWith(fontSize: 24, color: color),
        ),
      ],
    );
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: isMe
          ? [avatar, const SizedBox(width: 10), Flexible(child: texts)]
          : [Flexible(child: texts), const SizedBox(width: 10), avatar],
    );
  }
}

class _BotBadge extends StatelessWidget {
  const _BotBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: Border.all(color: NightMatchColors.rival.withValues(alpha: 0.45)),
    ),
    child: Text(
      label,
      style: context.matchText.caption.copyWith(
        fontSize: 9,
        fontWeight: FontWeight.w600,
        color: NightMatchColors.rival,
      ),
    ),
  );
}
