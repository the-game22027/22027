import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_turn_controls.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Hearts, category, turn pill, detector toggle, and secret mines strip
/// (`MinesPlay.dc.html`, `TURNS` phase).
class MinesTurnHeader extends StatelessWidget {
  const MinesTurnHeader({
    required this.category,
    required this.maxHearts,
    required this.myHearts,
    required this.rivalHearts,
    required this.myMinesLeft,
    required this.rivalMinesLeft,
    required this.safeApprox,
    required this.isMyTurn,
    required this.rivalName,
    required this.turnClock,
    required this.detectorUsesLeft,
    required this.detectorCostSeconds,
    required this.scanMode,
    required this.isBoom,
    required this.yourMines,
    required this.onToggleDetector,
    super.key,
  });

  final String category;
  final int maxHearts;
  final int myHearts;
  final int rivalHearts;
  final int myMinesLeft;
  final int rivalMinesLeft;
  final int? safeApprox;
  final bool isMyTurn;
  final String rivalName;
  final String turnClock;
  final int detectorUsesLeft;
  final int detectorCostSeconds;
  final bool scanMode;
  final bool isBoom;
  final List<MineRef> yourMines;
  final VoidCallback onToggleDetector;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cardEdge = scanMode
        ? NightMatchColors.yellowCard.withValues(alpha: 0.55)
        : isBoom
        ? NightMatchColors.wrong.withValues(alpha: 0.55)
        : NightMatchColors.chalk.withValues(alpha: 0.14);

    return Column(
      children: [
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 10),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.large),
            border: Border.all(color: cardEdge),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _HeartColumn(
                    filled: myHearts,
                    total: maxHearts,
                    color: NightMatchColors.amber,
                    caption: l10n.minesMyMinesCount(myMinesLeft),
                    alignEnd: false,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          category,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.matchText.label,
                        ),
                        if (safeApprox case final safe?) ...[
                          const SizedBox(height: 2),
                          Text(
                            l10n.minesSafeApprox(safe),
                            style: context.matchText.caption.copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _HeartColumn(
                    filled: rivalHearts,
                    total: maxHearts,
                    color: NightMatchColors.rival,
                    caption: l10n.minesRivalMinesCount(rivalMinesLeft),
                    alignEnd: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: NightMatchColors.chalk.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MinesTurnPill(
                      isMyTurn: isMyTurn,
                      label: isMyTurn
                          ? l10n.minesTurnYou
                          : l10n.minesRivalTurnPill(rivalName),
                    ),
                    if (isMyTurn)
                      MinesDetectorButton(
                        usesLeft: detectorUsesLeft,
                        costSeconds: detectorCostSeconds,
                        isArmed: scanMode,
                        onPressed: onToggleDetector,
                      )
                    else
                      Text(
                        turnClock,
                        style: context.matchText.digits.copyWith(
                          fontSize: 20,
                          color: NightMatchColors.rival,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (yourMines.isNotEmpty) ...[
          const SizedBox(height: MatchSpacing.small),
          MinesPrivateStrip(mines: yourMines),
        ],
      ],
    );
  }
}

class _HeartColumn extends StatelessWidget {
  const _HeartColumn({
    required this.filled,
    required this.total,
    required this.color,
    required this.caption,
    required this.alignEnd,
  });

  final int filled;
  final int total;
  final Color color;
  final String caption;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Icon(
              i < filled
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              size: 16,
              color: i < filled ? color : NightMatchColors.muted,
            ),
          ],
        ],
      ),
      const SizedBox(height: 4),
      Text(caption, style: context.matchText.caption.copyWith(fontSize: 11)),
    ],
  );
}
