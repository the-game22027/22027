import 'package:flutter/material.dart';
import 'package:the_game/core/design/games/game_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/social/presentation/widgets/squad_game_hero_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Party games sections on `SquadScreen` (artboard `SquadGamesNext`):
/// "ألعاب اللمّة" (rooms-only 3+ games) and "وتنفع للمّة كمان" (2+ games).
/// Only games that are built and playable appear here (JINX and BLUFF stay hidden until built).
///
/// TODO(DEC-97, DEC-38): the seat ranges mirror `config/battles.dev.json` (`gameTypes.*.players`,
/// `rooms.maxPlayers`) because no endpoint sends them yet. They only drive the readiness chip;
/// the server checks the player count when the host starts.
class SquadGroupGamesSection extends StatelessWidget {
  const SquadGroupGamesSection({
    required this.playerCount,
    required this.onOpenGame,
    required this.onShowGameGuide,
    super.key,
  });

  final int playerCount;
  final ValueChanged<GameType> onOpenGame;
  final ValueChanged<GameType> onShowGameGuide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(
          title: l10n.squadGroupGamesTitle,
          note: l10n.squadGroupGamesSubtitle,
          titleSize: 20,
        ),
        const SizedBox(height: 10),
        SquadGameHeroCard(
          key: const Key('squad-game-who-holds'),
          gameType: GameType.whoHolds,
          name: l10n.playWhoHoldsName,
          hook: l10n.squadGameUndercoverHook,
          minPlayers: 3,
          maxPlayers: 8,
          playerCount: playerCount,
          onOpen: () => onOpenGame(GameType.whoHolds),
          onShowHowToPlay: () => onShowGameGuide(GameType.whoHolds),
        ),
        const SizedBox(height: 10),
        SquadGameHeroCard(
          key: const Key('squad-game-imposter'),
          gameType: GameType.imposter,
          name: l10n.playImposterName,
          hook: l10n.squadGameImposterHook,
          minPlayers: 4,
          maxPlayers: 8,
          playerCount: playerCount,
          onOpen: () => onOpenGame(GameType.imposter),
          onShowHowToPlay: () => onShowGameGuide(GameType.imposter),
        ),
        const SizedBox(height: 10),
        SquadGameHeroCard(
          key: const Key('squad-game-exclusive'),
          gameType: GameType.exclusive,
          name: l10n.playExclusiveName,
          hook: l10n.squadGameSoloHook,
          minPlayers: 3,
          maxPlayers: 8,
          playerCount: playerCount,
          onOpen: () => onOpenGame(GameType.exclusive),
          onShowHowToPlay: () => onShowGameGuide(GameType.exclusive),
        ),
        const SizedBox(height: 18),
        _SectionHeading(
          title: l10n.squadAlsoGroupTitle,
          note: l10n.squadAlsoGroupSubtitle,
          titleSize: 16,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildTwoOrMoreCard(
                l10n,
                GameType.vault,
                l10n.playVaultName,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTwoOrMoreCard(
                l10n,
                GameType.thread,
                l10n.playThreadName,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The same card as on the play home: one card for a game everywhere.
  Widget _buildTwoOrMoreCard(
    AppLocalizations l10n,
    GameType gameType,
    String name,
  ) => GameCard(
    key: Key('squad-game-${gameType.name}'),
    gameType: gameType,
    name: name,
    seatsLabel: l10n.playSeatsTwoOrMore,
    onOpen: () => onOpenGame(gameType),
    onShowHowToPlay: () => onShowGameGuide(gameType),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.note,
    required this.titleSize,
  });

  final String title;
  final String note;
  final double titleSize;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Text(title, style: context.matchText.title.copyWith(fontSize: titleSize)),
      const SizedBox(width: MatchSpacing.small),
      Expanded(
        child: Text(
          note,
          style: context.matchText.caption.copyWith(fontSize: 12.5),
          textAlign: TextAlign.end,
        ),
      ),
    ],
  );
}
