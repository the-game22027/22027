import 'package:flutter/material.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/social/presentation/widgets/squad_game_hero_card.dart';
import 'package:the_game/features/social/presentation/widgets/squad_game_mini_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Party games sections on `SquadScreen` (`SquadNext.dc.html`):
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
          cardKey: const Key('squad-game-who-holds'),
          wordmark: 'UNDERCOVER',
          subtitle: l10n.squadGameUndercoverSubtitle,
          hook: l10n.squadGameUndercoverHook,
          worldArt: WorldArts.spotlight,
          minPlayers: 3,
          maxPlayers: 8,
          playerCount: playerCount,
          onOpen: () => onOpenGame(GameType.whoHolds),
          onShowHowToPlay: () => onShowGameGuide(GameType.whoHolds),
        ),
        const SizedBox(height: 10),
        SquadGameHeroCard(
          cardKey: const Key('squad-game-imposter'),
          wordmark: 'SUS',
          wordmarkSize: 34,
          subtitle: l10n.squadGameSusSubtitle,
          hook: l10n.squadGameSusHook,
          worldArt: WorldArts.spotlight,
          minPlayers: 4,
          maxPlayers: 8,
          playerCount: playerCount,
          onOpen: () => onOpenGame(GameType.imposter),
          onShowHowToPlay: () => onShowGameGuide(GameType.imposter),
        ),
        const SizedBox(height: 10),
        SquadGameHeroCard(
          cardKey: const Key('squad-game-exclusive'),
          wordmark: 'SOLO',
          wordmarkSize: 32,
          subtitle: l10n.squadGameSoloSubtitle,
          hook: l10n.squadGameSoloHook,
          worldArt: WorldArts.studio,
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
              child: SquadGameMiniCard(
                cardKey: const Key('squad-game-vault'),
                wordmark: 'VAULT',
                subtitle: l10n.squadGameVaultSubtitle,
                wordmarkColor: NightMatchColors.right,
                glowColor: NightMatchColors.right,
                onTap: () => onOpenGame(GameType.vault),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SquadGameMiniCard(
                cardKey: const Key('squad-game-thread'),
                wordmark: 'THREAD',
                subtitle: l10n.squadGameThreadSubtitle,
                underlineColor: NightMatchColors.accent.withValues(alpha: 0.55),
                onTap: () => onOpenGame(GameType.thread),
              ),
            ),
          ],
        ),
      ],
    );
  }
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
