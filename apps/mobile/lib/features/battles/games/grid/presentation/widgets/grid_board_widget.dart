import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_painters.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Shared 3×3 football tic-tac-toe board (`GridBoard.dc.html`).
class GridBoardWidget extends StatelessWidget {
  const GridBoardWidget({
    required this.rows,
    required this.cols,
    required this.cellOwners,
    required this.youId,
    required this.rivalName,
    this.claimedNames = const {},
    this.selectedCell,
    this.lastMiss,
    this.winningLine = const {},
    this.sampleAnswers = const {},
    this.onSelectCell,
    super.key,
  });

  final List<GridCriterion> rows;
  final List<GridCriterion> cols;
  final Map<GridCell, String> cellOwners;
  final String youId;
  final String rivalName;
  final Map<GridCell, String> claimedNames;
  final GridCell? selectedCell;
  final GridTurnMissed? lastMiss;
  final Set<GridCell> winningLine;
  final Map<GridCell, EntityRef> sampleAnswers;
  final ValueChanged<GridCell>? onSelectCell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isResultStage = winningLine.isNotEmpty || sampleAnswers.isNotEmpty;
    return Semantics(
      label: l10n.gridBoardSemanticsLabel,
      child: Center(
        // The board is 342 wide at most; on a narrower screen the cells shrink to fit, never overflow.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardWidth = constraints.maxWidth.isFinite
                ? math.min(342.0, constraints.maxWidth)
                : 342.0;
            final cellSize = math.min(
              86.0,
              (boardWidth - 64 - 6 * cols.length) / cols.length,
            );
            return SizedBox(
              width: boardWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 64, height: 64),
                      for (var c = 0; c < cols.length; c++) ...[
                        const SizedBox(width: 6),
                        SizedBox(
                          width: cellSize,
                          height: 64,
                          child: _CriterionHeader(entity: cols[c].entity),
                        ),
                      ],
                    ],
                  ),
                  for (var r = 0; r < rows.length; r++) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        SizedBox(
                          width: 64,
                          height: cellSize,
                          child: _CriterionHeader(entity: rows[r].entity),
                        ),
                        for (var c = 0; c < cols.length; c++) ...[
                          const SizedBox(width: 6),
                          SizedBox(
                            width: cellSize,
                            height: cellSize,
                            child: _buildTile(
                              GridCell(row: r, col: c),
                              isResultStage,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTile(GridCell cell, bool isResultStage) {
    final owner = cellOwners[cell];
    final isSelected = owner == null && selectedCell == cell;
    return GridCellTile(
      cell: cell,
      owner: owner,
      youId: youId,
      rivalName: rivalName,
      isSelected: isSelected,
      isWin: winningLine.contains(cell),
      isMissed: isGridCellMissed(
        cell: cell,
        owner: owner,
        isSelected: isSelected,
        lastMiss: lastMiss,
        isResultStage: isResultStage,
      ),
      claimedName: claimedNames[cell],
      missedName: lastMiss?.answer?.name,
      sample: owner == null ? sampleAnswers[cell] : null,
      onTap: onSelectCell == null ? null : () => onSelectCell!(cell),
    );
  }
}

class _CriterionHeader extends StatelessWidget {
  const _CriterionHeader({required this.entity});

  final EntityRef entity;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: NightMatchColors.raisedHigh,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          shortGridCriterionCode(entity),
          style: context.matchText.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        entity.name,
        maxLines: 2,
        textAlign: TextAlign.center,
        style: context.matchText.label.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}
