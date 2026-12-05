import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/games/game_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_guide_dialog.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "الألعاب" and every game as a card, two to a row (artboard `PlayHomeNext`). A card customizes
/// the game; its (i) shows how it plays. A sliver: rows are built only near the screen, so a card
/// scrolled far away is gone and its scene stops ticking.
class PlayGamesGrid extends StatelessWidget {
  const PlayGamesGrid({super.key});

  static const _cardsPerRow = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rowCount = (playableGameTypes.length / _cardsPerRow).ceil();
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(l10n.playGamesTitle, style: context.matchText.title),
                const SizedBox(width: MatchSpacing.medium),
                Expanded(
                  child: Text(
                    l10n.playGamesHint,
                    style: context.matchText.caption.copyWith(fontSize: 12.5),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverList.builder(
          itemCount: rowCount,
          itemBuilder: (context, row) => _buildRow(context, row),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, int row) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        for (var slot = 0; slot < _cardsPerRow; slot++) ...[
          if (slot > 0) const SizedBox(width: 12),
          Expanded(child: _buildCardOrGap(context, row * _cardsPerRow + slot)),
        ],
      ],
    ),
  );

  Widget _buildCardOrGap(BuildContext context, int index) =>
      index < playableGameTypes.length
      ? _cardFor(context, playableGameTypes[index])
      : const SizedBox.shrink();

  Widget _cardFor(BuildContext context, GameType gameType) {
    final l10n = AppLocalizations.of(context);
    return GameCard(
      gameType: gameType,
      name: describeGameGuide(gameType, l10n).name,
      seatsLabel: describeGameSeats(findGameSeats(gameType), l10n),
      onOpen: () => context.push(PlayPaths.gameSetup(gameType)),
      onShowHowToPlay: () => showGameGuideDialog(context, gameType),
    );
  }
}
