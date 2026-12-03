import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_reveal.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_reading_grid.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_result_header.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_result_player.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// `RadarResult`, `RadarResultLost` and `RadarResultNobody`: who found whom, the two hidden
/// players and your readings. Everything is what `round:result` said (`08` §22.1).
class RadarResultView extends StatelessWidget {
  const RadarResultView({
    required this.battle,
    required this.reveal,
    super.key,
  });

  final BattleState battle;
  final RadarReveal reveal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalId = rival?.participantId ?? '';
    final rivalName = rival?.displayName ?? '';
    final didIFind =
        reveal.outcome == RadarOutcome.found && reveal.finderId == youId;
    final didRivalFind =
        reveal.outcome == RadarOutcome.found && reveal.finderId == rivalId;
    final mine = reveal.guessesOf(youId);
    final huntedByMe = reveal.hiddenBy(rivalId);
    final hiddenByMe = reveal.hiddenBy(youId);
    final foundRow = didIFind && mine.isNotEmpty ? mine.last : null;
    String tileText(RadarAxis axis) =>
        foundRow?.tiles
            .where((tile) => tile.axis == axis)
            .firstOrNull
            ?.value
            ?.text ??
        '';
    final header = _describeOutcome(
      l10n: l10n,
      didIFind: didIFind,
      didRivalFind: didRivalFind,
      rivalName: rivalName,
      youId: youId,
      rivalId: rivalId,
      huntedByMeName: huntedByMe?.name ?? '',
      hiddenByMeName: hiddenByMe?.name ?? '',
      myGuessCount: mine.length,
    );
    return BattleScaffold(
      world: RadarWorld(
        mode: didIFind
            ? RadarMode.win
            : didRivalFind
            ? RadarMode.lose
            : RadarMode.hunt,
      ),
      bar: BattleBarOfState(battle: battle),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RadarResultHeader(
              title: header.title,
              titleColor: header.titleColor,
              points: header.points,
              pointsColor: header.pointsColor,
              subtitle: header.subtitle,
            ),
            const SizedBox(height: MatchSpacing.large),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: RadarResultPlayer(
                    heading: l10n.radarResultMine(rivalName),
                    name: huntedByMe?.name ?? '',
                    detail: foundRow == null
                        ? null
                        : l10n.radarResultMeta(
                            tileText(RadarAxis.nation),
                            tileText(RadarAxis.position),
                            tileText(RadarAxis.born),
                          ),
                    edge: NightMatchColors.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RadarResultPlayer(
                    heading: l10n.radarResultTheirs(rivalName),
                    name: hiddenByMe?.name ?? '',
                    detail: l10n.radarResultRivalGuesses(
                      rivalName,
                      reveal.guessesOf(rivalId).length,
                    ),
                    edge: NightMatchColors.rival,
                  ),
                ),
              ],
            ),
            const SizedBox(height: MatchSpacing.large),
            RadarReadingGrid(
              guesses: mine,
              axes: defaultRadarAxes,
              highlightedRow: didIFind ? mine.length - 1 : null,
            ),
          ],
        ),
      ),
    );
  }

  ({
    String title,
    Color titleColor,
    String points,
    Color pointsColor,
    String subtitle,
  })
  _describeOutcome({
    required AppLocalizations l10n,
    required bool didIFind,
    required bool didRivalFind,
    required String rivalName,
    required String youId,
    required String rivalId,
    required String huntedByMeName,
    required String hiddenByMeName,
    required int myGuessCount,
  }) {
    final myPoints = reveal.pointsByParticipant[youId] ?? 0;
    final rivalPoints = reveal.pointsByParticipant[rivalId] ?? 0;
    if (didIFind) {
      return (
        title: l10n.radarResultFound,
        titleColor: NightMatchColors.right,
        points: l10n.radarResultPointsMe(myPoints),
        pointsColor: NightMatchColors.accent,
        subtitle: l10n.radarResultFoundSub(huntedByMeName, myGuessCount),
      );
    }
    if (didRivalFind) {
      return (
        title: l10n.radarResultLost(rivalName),
        titleColor: NightMatchColors.wrong,
        points: l10n.radarResultPointsRival(rivalName, rivalPoints),
        pointsColor: NightMatchColors.rival,
        subtitle: l10n.radarResultLostSub(
          huntedByMeName,
          rivalName,
          hiddenByMeName,
        ),
      );
    }
    final (points, color) = reveal.winnerIds.contains(youId)
        ? (l10n.radarResultPointsMe(myPoints), NightMatchColors.accent)
        : reveal.winnerIds.contains(rivalId)
        ? (
            l10n.radarResultPointsRival(rivalName, rivalPoints),
            NightMatchColors.rival,
          )
        : (l10n.radarResultDraw, NightMatchColors.muted);
    return (
      title: l10n.radarResultNobody,
      titleColor: NightMatchColors.ink,
      points: points,
      pointsColor: color,
      subtitle: l10n.radarResultNobodySub(
        reveal.bestHits[youId] ?? 0,
        rivalName,
        reveal.bestHits[rivalId] ?? 0,
      ),
    );
  }
}
