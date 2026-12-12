import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_moments.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_tile.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_criterion_header.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Shared 3×3 football tic-tac-toe board (`GridBoard.dc.html`), with the moments of games UX
/// pass §11.1 on its cells. At the round's end the winning cells pop one after another and the
/// others fade back: nothing is drawn over the names.
class GridBoardWidget extends StatelessWidget {
  const GridBoardWidget({
    required this.rows,
    required this.cols,
    required this.cellOwners,
    required this.youId,
    required this.rivalName,
    this.claimedNames = const {},
    this.selectedCell,
    this.justClaimedCell,
    this.lastMiss,
    this.winningLine = const [],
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

  /// The cell the last `grid:claimed` took: it wears a ✓.
  final GridCell? justClaimedCell;
  final GridTurnMissed? lastMiss;

  /// The three winning cells in line order, or empty.
  final List<GridCell> winningLine;
  final Map<GridCell, EntityRef> sampleAnswers;
  final ValueChanged<GridCell>? onSelectCell;

  static const _headerSize = 64.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              (boardWidth - _headerSize - _gap * cols.length) / cols.length,
            );
            return SizedBox(width: boardWidth, child: _buildGrid(cellSize));
          },
        ),
      ),
    );
  }

  Widget _buildGrid(double cellSize) {
    final isResultStage = winningLine.isNotEmpty || sampleAnswers.isNotEmpty;
    final samples = sampleAnswers.keys.toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const SizedBox(width: _headerSize, height: _headerSize),
            for (final col in cols) ...[
              const SizedBox(width: _gap),
              SizedBox(
                width: cellSize,
                height: _headerSize,
                child: GridCriterionHeader(criterion: col),
              ),
            ],
          ],
        ),
        for (var r = 0; r < rows.length; r++) ...[
          const SizedBox(height: _gap),
          Row(
            children: [
              SizedBox(
                width: _headerSize,
                height: cellSize,
                child: GridCriterionHeader(criterion: rows[r]),
              ),
              for (var c = 0; c < cols.length; c++) ...[
                const SizedBox(width: _gap),
                SizedBox.square(
                  dimension: cellSize,
                  child: _buildTile(
                    GridCell(row: r, col: c),
                    isResultStage,
                    samples,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTile(GridCell cell, bool isResultStage, List<GridCell> samples) {
    final owner = cellOwners[cell];
    final isSelected = owner == null && selectedCell == cell;
    final isMissed = isGridCellMissed(
      cell: cell,
      owner: owner,
      isSelected: isSelected,
      lastMiss: lastMiss,
      isResultStage: isResultStage,
    );
    final sample = owner == null ? sampleAnswers[cell] : null;
    return GridCellMoments(
      isSelected: isSelected,
      claimColor: owner != null && cell == justClaimedCell && !isResultStage
          ? (owner == youId ? NightMatchColors.accent : NightMatchColors.rival)
          : null,
      missSignal: isMissed ? lastMiss : null,
      sampleOrder: sample == null ? null : samples.indexOf(cell),
      winOrder: winningLine.contains(cell) ? winningLine.indexOf(cell) : null,
      isFadedBack: winningLine.isNotEmpty && !winningLine.contains(cell),
      child: GridCellTile(
        cell: cell,
        owner: owner,
        youId: youId,
        rivalName: rivalName,
        isSelected: isSelected,
        isWin: winningLine.contains(cell),
        isMissed: isMissed,
        claimedName: claimedNames[cell],
        missedName: lastMiss?.answer?.name,
        sample: sample,
        onTap: onSelectCell == null ? null : () => onSelectCell!(cell),
      ),
    );
  }
}
