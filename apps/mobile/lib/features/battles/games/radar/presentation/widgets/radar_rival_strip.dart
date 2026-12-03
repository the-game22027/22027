import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The rival's radar (artboard `RadarHunt`): one small strip of six colours per guess they made,
/// never a name, a value or an arrow (DEC-93 a).
class RadarRivalStrip extends StatelessWidget {
  const RadarRivalStrip({
    required this.rivalName,
    required this.guesses,
    required this.maxGuesses,
    super.key,
  });

  final String rivalName;
  final List<RadarGuess> guesses;
  final int maxGuesses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = context.matchText.caption.copyWith(fontSize: 12);
    return SolidCard(
      radius: 14,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.radarRivalRadar(rivalName),
                style: caption.copyWith(
                  color: NightMatchColors.rival,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${guesses.length}',
                      style: context.matchText.digits.copyWith(fontSize: 12),
                    ),
                    TextSpan(text: ' ${l10n.radarGuessesOf(maxGuesses)}'),
                  ],
                ),
                style: caption,
              ),
            ],
          ),
          if (guesses.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [for (final guess in guesses) _MiniReading(guess)],
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniReading extends StatelessWidget {
  const _MiniReading(this.guess);

  final RadarGuess guess;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (index, tile) in guess.tiles.indexed) ...[
        if (index > 0) const SizedBox(width: 2),
        Container(
          width: 9,
          height: 14,
          decoration: BoxDecoration(
            color: switch (tile.state) {
              RadarTileState.hit => NightMatchColors.right,
              RadarTileState.near => NightMatchColors.yellowCard,
              RadarTileState.miss => NightMatchColors.raisedHigh,
            },
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    ],
  );
}
