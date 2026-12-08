import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Lineups" on a pitch: the away team in the top half, the home team in the bottom half, each
/// starter at its grid place (rows from its own goal, columns across).
class LineupPitchCard extends StatelessWidget {
  const LineupPitchCard({
    required this.match,
    required this.lineups,
    super.key,
  });

  final HubMatch match;
  final List<HubLineup> lineups;

  static const _height = 420.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final home = lineups
        .where((lineup) => lineup.side == HubSide.home)
        .firstOrNull;
    final away = lineups
        .where((lineup) => lineup.side == HubSide.away)
        .firstOrNull;
    final formations = [
      if (home?.formation case final formation?)
        '${match.homeTeam.name} ${formatFormation(formation)}',
      if (away?.formation case final formation?)
        '${match.awayTeam.name} ${formatFormation(formation)}',
    ].join(' · ');
    return DetailsCard(
      title: l10n.matchDetailsLineupTitle,
      caption: formations.isEmpty ? null : formations,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MatchRadius.large),
        child: SizedBox(
          height: _height,
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                const Positioned.fill(child: _PitchMarkings()),
                if (away != null)
                  ..._placePlayers(away, constraints.maxWidth, isTopHalf: true),
                if (home != null)
                  ..._placePlayers(
                    home,
                    constraints.maxWidth,
                    isTopHalf: false,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _placePlayers(
    HubLineup lineup,
    double width, {
    required bool isTopHalf,
  }) {
    final placed = lineup.starters
        .where((player) => player.gridRow != null)
        .toList();
    final rows = placed
        .map((player) => player.gridRow!)
        .fold(1, (a, b) => a > b ? a : b);
    final half = _height / 2;
    return [
      for (final player in placed)
        () {
          final inRow = placed
              .where((other) => other.gridRow == player.gridRow)
              .length;
          final x = width * (player.gridColumn ?? 1) / (inRow + 1);
          final depth = (player.gridRow! - 1) / (rows == 1 ? 1 : rows - 1);
          final y = isTopHalf
              ? 10 + depth * (half - 60)
              : _height - 50 - depth * (half - 60);
          return Positioned(
            left: x - 32,
            top: y,
            width: 64,
            child: _PlayerMark(
              player: player,
              isHome: lineup.side == HubSide.home,
            ),
          );
        }(),
    ];
  }
}

class _PlayerMark extends StatelessWidget {
  const _PlayerMark({required this.player, required this.isHome});

  final HubLineupPlayer player;
  final bool isHome;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isHome ? NightMatchColors.accent : NightMatchColors.rival,
        ),
        child: Text(
          player.shirtNumber?.toString() ?? '',
          style: context.matchText.digits.copyWith(
            fontSize: 12,
            color: NightMatchColors.onAccent,
          ),
        ),
      ),
      const SizedBox(height: 2),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          player.name.split(' ').last,
          style: context.matchText.caption.copyWith(
            fontSize: 10,
            color: NightMatchColors.chalk,
          ),
        ),
      ),
    ],
  );
}

class _PitchMarkings extends StatelessWidget {
  const _PitchMarkings();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: Stack(
      children: [
        const Center(
          child: Divider(height: 1, color: NightMatchColors.faintLine),
        ),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.faintLine),
            ),
          ),
        ),
        const SizedBox(width: MatchSpacing.tiny),
      ],
    ),
  );
}
