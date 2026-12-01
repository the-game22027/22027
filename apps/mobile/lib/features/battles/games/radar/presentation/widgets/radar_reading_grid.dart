import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_labels.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_tile_cell.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Your readings as the artboards draw them: a head row with the six axes, then one row per
/// guess with the guessed name and its six tiles. [highlightedRow] colours one name green (the
/// player you found).
class RadarReadingGrid extends StatelessWidget {
  const RadarReadingGrid({
    required this.guesses,
    required this.axes,
    this.highlightedRow,
    super.key,
  });

  final List<RadarGuess> guesses;
  final List<RadarAxis> axes;
  final int? highlightedRow;

  static const _nameWidth = 62.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = context.matchText.caption.copyWith(fontSize: 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: _nameWidth,
              child: Text(l10n.radarGuessColumn, style: caption),
            ),
            for (final axis in axes) ...[
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  describeRadarAxis(axis, l10n),
                  textAlign: TextAlign.center,
                  style: caption,
                ),
              ),
            ],
          ],
        ),
        for (final (index, guess) in guesses.indexed) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              SizedBox(
                width: _nameWidth,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    guess.entity?.name ?? '',
                    style: context.matchText.label.copyWith(
                      fontSize: 12,
                      height: 1.25,
                      color: index == highlightedRow
                          ? NightMatchColors.right
                          : NightMatchColors.ink,
                    ),
                  ),
                ),
              ),
              for (final tile in guess.tiles) ...[
                const SizedBox(width: 4),
                Expanded(child: RadarTileCell(tile: tile)),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
