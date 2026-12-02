import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board_geometry.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_cell_style.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_live_status.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The board during play: your cells accent and the rival's orange whichever side you connect,
/// the racing cell lit, and only the cells you may pick (or clear) tappable.
class HexLiveBoard extends StatelessWidget {
  const HexLiveBoard({
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.status,
    required this.isClearMode,
    required this.onCellTap,
    required this.geometry,
    super.key,
  });

  final HexRound round;
  final String youId;
  final String rivalName;
  final HexLiveStatus status;
  final bool isClearMode;
  final ValueChanged<int>? onCellTap;
  final HexBoardGeometry geometry;

  HexCellOwner _ownerOf(int cell) => switch (round.owners[cell]) {
    null => HexCellOwner.none,
    final owner when owner == youId => HexCellOwner.mine,
    _ => HexCellOwner.rival,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWestEast = status.isWestEast;
    final myColor = NightMatchColors.accent;
    final rivalColor = NightMatchColors.rival;
    // While one player picks, the other's bars dim.
    final myBars = status.isRivalPick ? 0.45 : 1.0;
    final rivalBars = status.isMyPick ? 0.45 : 1.0;
    bool isTappable(int cell) =>
        status.isMyPick &&
        (isClearMode
            ? _ownerOf(cell) == HexCellOwner.rival
            : _ownerOf(cell) == HexCellOwner.none);
    final tap = onCellTap;
    return HexBoard(
      geometry: geometry,
      letters: round.board,
      styles: [
        for (var cell = 0; cell < round.board.length; cell++)
          HexCellStyle.forPlay(
            owner: _ownerOf(cell),
            isRacing: status.isRacing && round.racingCell == cell,
            isPickable: status.isMyPick && !isClearMode,
            isClearTarget:
                status.isMyPick &&
                isClearMode &&
                _ownerOf(cell) == HexCellOwner.rival,
          ),
      ],
      westEastColor: isWestEast ? myColor : rivalColor,
      northSouthColor: isWestEast ? rivalColor : myColor,
      westEastOpacity: isWestEast ? myBars : rivalBars,
      northSouthOpacity: isWestEast ? rivalBars : myBars,
      northSouthLabel: l10n.hexNorthSouthLabel(
        isWestEast ? rivalName : l10n.hexYou,
      ),
      borderColor: status.isMyPick && isClearMode
          ? NightMatchColors.accent
          : status.isRacing
          ? NightMatchColors.accent.withValues(alpha: 0.45)
          : NightMatchColors.chalk.withValues(alpha: 0.14),
      onCellTap: tap == null
          ? null
          : (cell) {
              if (isTappable(cell)) tap(cell);
            },
    );
  }
}
