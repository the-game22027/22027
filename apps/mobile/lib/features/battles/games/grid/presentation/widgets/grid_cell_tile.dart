import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_animations.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_painters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Single cell inside [GridBoardWidget] (`GridBoard.dc.html`: empty, selected, mine, win, rival, missed, sample).
class GridCellTile extends StatelessWidget {
  const GridCellTile({
    required this.cell,
    required this.owner,
    required this.youId,
    required this.rivalName,
    required this.isSelected,
    required this.isWin,
    required this.isMissed,
    this.claimedName,
    this.missedName,
    this.sample,
    this.onTap,
    super.key,
  });

  final GridCell cell;
  final String? owner;
  final String youId;
  final String rivalName;
  final bool isSelected;
  final bool isWin;
  final bool isMissed;
  final String? claimedName;
  final String? missedName;
  final EntityRef? sample;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    var bg = NightMatchColors.raised;
    Color? borderColor = NightMatchColors.line;
    var borderWidth = 1.0;
    var fg = NightMatchColors.ink;
    var top = '';
    var label = '';
    List<BoxShadow>? boxShadow;
    var isDashedSample = false;

    if (owner == youId) {
      bg = NightMatchColors.accent;
      borderColor = null;
      fg = NightMatchColors.onAccent;
      top = l10n.battleYou;
      label = claimedName ?? '✓';
      if (isWin) {
        boxShadow = [
          BoxShadow(
            color: NightMatchColors.accent.withValues(alpha: 0.60),
            blurRadius: 18,
          ),
        ];
      }
    } else if (owner != null) {
      bg = NightMatchColors.rival;
      borderColor = null;
      fg = NightMatchColors.pitchNight;
      top = rivalName;
      label = claimedName ?? '✓';
      if (isWin) {
        boxShadow = [
          BoxShadow(
            color: NightMatchColors.rival.withValues(alpha: 0.60),
            blurRadius: 18,
          ),
        ];
      }
    } else if (isSelected) {
      bg = NightMatchColors.raisedHigh;
      borderColor = NightMatchColors.accent;
      borderWidth = 2;
      fg = NightMatchColors.accent;
      top = l10n.gridCellSelectedTop;
      label = isRtl ? '؟' : '?';
      boxShadow = [
        BoxShadow(
          color: NightMatchColors.accent.withValues(alpha: 0.35),
          blurRadius: 16,
        ),
      ];
    } else if (isMissed) {
      bg = NightMatchColors.raised;
      borderColor = NightMatchColors.wrong;
      borderWidth = 2;
      fg = NightMatchColors.wrong;
      top = l10n.gridCellMissedTop;
      label = missedName ?? '✗';
    } else if (sample != null) {
      bg = Colors.transparent;
      borderColor = null;
      fg = NightMatchColors.muted;
      top = l10n.gridCellSampleTop;
      label = sample!.name;
      isDashedSample = true;
    }

    final content = Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: borderColor == null
            ? null
            : Border.all(color: borderColor, width: borderWidth),
        boxShadow: boxShadow,
      ),
      padding: const EdgeInsetsDirectional.all(6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (top.isNotEmpty)
            Text(
              top,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.caption.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: fg.withValues(alpha: 0.85),
              ),
            ),
          if (top.isNotEmpty && label.isNotEmpty) const SizedBox(height: 2),
          if (label.isNotEmpty)
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.label.copyWith(
                fontSize: 13,
                height: 1.25,
                color: fg,
              ),
            ),
        ],
      ),
    );

    final painted = isDashedSample
        ? CustomPaint(
            painter: const DashedRoundedBorderPainter(
              color: NightMatchColors.line,
            ),
            child: content,
          )
        : content;

    return GestureDetector(
      key: Key('grid-cell-${cell.row}-${cell.col}'),
      behavior: HitTestBehavior.opaque,
      onTap: owner == null ? onTap : null,
      child: GridClaimPop(owner: owner, child: painted),
    );
  }
}

/// Helper to test whether [cell] should show the red missed outline.
bool isGridCellMissed({
  required GridCell cell,
  required String? owner,
  required bool isSelected,
  required GridTurnMissed? lastMiss,
  required bool isResultStage,
}) =>
    owner == null &&
    !isSelected &&
    !isResultStage &&
    lastMiss?.cell == cell &&
    lastMiss?.wasSkipped == false;
