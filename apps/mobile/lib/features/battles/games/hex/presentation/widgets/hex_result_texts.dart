import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_reveal.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_result_summary.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The words of `HexResult`, from the reveal and the board as last seen; nothing is decided here.
class HexResultTexts {
  const HexResultTexts({
    required this.reveal,
    required this.board,
    required this.youId,
    required this.rivalId,
    required this.rivalName,
    required this.config,
    required this.l10n,
  });

  final HexReveal reveal;
  final HexRound board;
  final String youId;
  final String rivalId;
  final String rivalName;
  final Map<String, Object?> config;
  final AppLocalizations l10n;

  bool get _isWon => reveal.winnerIds.contains(youId);
  bool get _isWestEast => board.sides[youId] != HexSide.northSouth;
  int get _maxPicks => config['maxPicks'] is num
      ? (config['maxPicks'] as num).toInt()
      : board.picks;

  String get headline => reveal.winnerIds.isEmpty
      ? l10n.hexMaxPicks
      : _isWon
      ? l10n.hexYouConnected
      : l10n.hexRivalConnected(rivalName);

  String get summary {
    final count = reveal.path.length;
    if (reveal.winnerIds.isEmpty) return l10n.hexMaxPicksLine(_maxPicks);
    if (_isWon) {
      return _isWestEast
          ? l10n.hexYouConnectedLineWestEast(count)
          : l10n.hexYouConnectedLineNorthSouth(count);
    }
    return _isWestEast
        ? l10n.hexRivalConnectedLineNorthSouth(rivalName, count)
        : l10n.hexRivalConnectedLineWestEast(rivalName, count);
  }

  HexResultSummary buildSummary() {
    final last = board.lastRace;
    final hasMoment =
        reveal.end == HexBoardEnd.connected &&
        last != null &&
        last.winnerId != null &&
        last.player != null;
    final letter = last == null ? '' : board.board[last.cell];
    final total = switch (config['clear']) {
      {'usesPerBattle': final num uses} => uses.toInt(),
      _ => 1,
    };
    final mine = board.clearsLeft[youId] ?? total;
    final theirs = board.clearsLeft[rivalId] ?? total;
    return HexResultSummary(
      stats: [
        HexResultStat(
          l10n.hexStatYourCells,
          reveal.countCellsOf(youId),
          NightMatchColors.accent,
        ),
        HexResultStat(
          l10n.hexStatRivalCells(rivalName),
          reveal.countCellsOf(rivalId),
          NightMatchColors.rival,
        ),
        HexResultStat(l10n.hexStatPicks, board.picks, NightMatchColors.ink),
      ],
      momentTitle: hasMoment
          ? l10n.hexKeyMomentTitle
          : l10n.hexMaxPicksWhyTitle,
      momentText: !hasMoment
          ? l10n.hexMaxPicksWhy(_maxPicks)
          : last.winnerId == youId
          ? l10n.hexKeyMomentYou(letter, last.player!.name)
          : l10n.hexKeyMomentRival(rivalName, letter, last.player!.name),
      momentColor: !hasMoment
          ? NightMatchColors.muted
          : last.winnerId == youId
          ? NightMatchColors.accent
          : NightMatchColors.rival,
      clearSummary:
          '${mine < total ? l10n.hexClearSummaryYouUsed : l10n.hexClearSummaryYouLeft(mine, total)} · '
          '${theirs < total ? l10n.hexClearSummaryRivalUsed(rivalName) : l10n.hexClearSummaryRivalLeft(rivalName)}',
    );
  }
}
