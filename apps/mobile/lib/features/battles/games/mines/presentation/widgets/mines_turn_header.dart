import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_heart_column.dart';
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

  /// The hearts of a full round; `null` draws only the hearts each player has.
  final int? maxHearts;
  final int? myHearts;
  final int? rivalHearts;
  final int myMinesLeft;
  final int? rivalMinesLeft;
  final int? safeApprox;
  final bool isMyTurn;
  final String rivalName;
  final String turnClock;

  /// Both `null` while the server has not described the detector: the button is left out.
  final int? detectorUsesLeft;
  final int? detectorCostSeconds;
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
                  MinesHeartColumn(
                    filled: myHearts,
                    total: maxHearts,
                    color: NightMatchColors.accent,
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
                  MinesHeartColumn(
                    filled: rivalHearts,
                    total: maxHearts,
                    color: NightMatchColors.rival,
                    caption: switch (rivalMinesLeft) {
                      final left? => l10n.minesRivalMinesCount(left),
                      null => null,
                    },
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
                      if ((detectorUsesLeft, detectorCostSeconds) case (
                        final usesLeft?,
                        final costSeconds?,
                      ))
                        MinesDetectorButton(
                          usesLeft: usesLeft,
                          costSeconds: costSeconds,
                          isArmed: scanMode,
                          onPressed: onToggleDetector,
                        )
                      else
                        const SizedBox.shrink()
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
