import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_clear_button.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Your pick (`HexMyPick`, and `HexClear` in clear mode): what to do, the "شيلها" button, and
/// the cells and clears each player has.
class HexMyPickCard extends StatelessWidget {
  const HexMyPickCard({
    required this.rivalName,
    required this.isWestEast,
    required this.isClearMode,
    required this.myClearsLeft,
    required this.rivalClearsLeft,
    required this.clearsPerBattle,
    required this.canClear,
    required this.myCells,
    required this.rivalCells,
    required this.onToggleClear,
    super.key,
  });

  final String rivalName;
  final bool isWestEast;
  final bool isClearMode;
  final int myClearsLeft;
  final int rivalClearsLeft;
  final int clearsPerBattle;

  /// A clear is left and the rival holds a cell.
  final bool canClear;
  final int myCells;
  final int rivalCells;
  final VoidCallback onToggleClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = context.matchText.caption.copyWith(fontSize: 11.5);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: isClearMode
              ? NightMatchColors.accent
              : NightMatchColors.accent.withValues(alpha: 0.42),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isClearMode
                      ? l10n.hexPickClearTitle(rivalName)
                      : l10n.hexPickTitle,
                  style: context.matchText.label.copyWith(
                    fontSize: 15,
                    color: NightMatchColors.accent,
                  ),
                ),
              ),
              Text(
                isWestEast
                    ? l10n.hexDirectionWestEast
                    : l10n.hexDirectionNorthSouth,
                style: caption,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isClearMode
                ? l10n.hexPickClearHint(rivalName)
                : isWestEast
                ? l10n.hexPickHintWestEast
                : l10n.hexPickHintNorthSouth,
            style: context.matchText.caption.copyWith(
              fontSize: 12.5,
              height: 1.55,
            ),
          ),
          if (canClear || myClearsLeft <= 0) ...[
            const SizedBox(height: 10),
            HexClearButton(
              label: myClearsLeft <= 0
                  ? l10n.hexClearUsed(myClearsLeft, clearsPerBattle)
                  : isClearMode
                  ? l10n.hexClearCancel
                  : l10n.hexClearButton(
                      rivalName,
                      myClearsLeft,
                      clearsPerBattle,
                    ),
              isActive: isClearMode,
              onTap: myClearsLeft <= 0 ? null : onToggleClear,
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: NightMatchColors.faintLine),
          const SizedBox(height: MatchSpacing.tiny),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.hexCellCounts(myCells, rivalName, rivalCells),
                  style: caption,
                ),
              ),
              Text(
                l10n.hexRivalClears(
                  rivalName,
                  rivalClearsLeft,
                  clearsPerBattle,
                ),
                style: caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The rival's pick (`HexPlay`, rival's turn): three dots and a nudge to be ready.
class HexRivalPickCard extends StatelessWidget {
  const HexRivalPickCard({required this.rivalName, super.key});

  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.hexRivalPicking(rivalName),
            style: context.matchText.label.copyWith(
              fontSize: 15,
              color: NightMatchColors.rival,
            ),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final alpha in const [1.0, 0.55, 0.25])
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 3,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: NightMatchColors.rival.withValues(alpha: alpha),
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 10),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.hexRivalPickingNote,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 12.5,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
