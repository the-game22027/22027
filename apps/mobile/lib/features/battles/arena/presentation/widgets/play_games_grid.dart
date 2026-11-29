import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_guide_dialog.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "الألعاب" and every game as a card, two to a row (artboard `PlayHomeNext`). A card customizes
/// the game; its (i) shows how it plays.
class PlayGamesGrid extends StatelessWidget {
  const PlayGamesGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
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
        const SizedBox(height: 12),
        for (var index = 0; index < playableGameTypes.length; index += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (var slot = 0; slot < 2; slot++) ...[
                  if (slot > 0) const SizedBox(width: 12),
                  Expanded(
                    child: index + slot < playableGameTypes.length
                        ? _cardFor(context, playableGameTypes[index + slot])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _cardFor(BuildContext context, GameType gameType) => GameCard(
    gameType: gameType,
    onOpen: () => context.push(PlayPaths.gameSetup(gameType)),
    onShowHowToPlay: () => showGameGuideDialog(context, gameType),
  );
}
