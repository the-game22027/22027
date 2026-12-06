import 'package:flutter/material.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/games/game_wordmark.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';

/// Behind the setup (artboard `GameSetupNext`): the night with the game's colour glowing at the top.
class GameSetupBackdrop extends StatelessWidget {
  const GameSetupBackdrop({required this.gameType, super.key});

  final GameType gameType;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: NightMatchColors.pitchNight,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.1,
          colors: [
            findGameAccentColor(gameType).withValues(alpha: 0.2),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          stops: const [0, 0.55],
        ),
      ),
    ),
  );
}

/// The game's animated scene in its own frame; nothing is laid over it.
class GameSetupHero extends StatelessWidget {
  const GameSetupHero({required this.gameType, super.key});

  final GameType gameType;

  static const height = 196.0;

  @override
  Widget build(BuildContext context) {
    final accent = findGameAccentColor(gameType);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.08), spreadRadius: 4),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: SizedBox(
          height: height,
          child: GameArt(gameType: gameType),
        ),
      ),
    );
  }
}

/// Who the game is: its logo, its name and one line.
class GameSetupIdentity extends StatelessWidget {
  const GameSetupIdentity({
    required this.gameType,
    required this.name,
    required this.tagline,
    super.key,
  });

  final GameType gameType;
  final String name;
  final String tagline;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: name,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GameWordmark(gameType: gameType, scale: 0.82),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ExcludeSemantics(
              child: Text(
                name,
                style: context.matchText.title.copyWith(fontSize: 26),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          tagline,
          style: context.matchText.body.copyWith(
            fontSize: 15,
            height: 1.6,
            color: NightMatchColors.chalk,
          ),
        ),
      ],
    ),
  );
}

/// Three facts, each in its own tile: how many play, the rounds, how long a match lasts.
class GameSetupFacts extends StatelessWidget {
  const GameSetupFacts({
    required this.gameType,
    required this.facts,
    super.key,
  });

  final GameType gameType;

  /// Value and label of each tile, in order.
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final accent = findGameAccentColor(gameType);
    return Row(
      children: [
        for (final (index, (value, label)) in facts.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: NightMatchColors.faintLine),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 6,
                ),
                child: Column(
                  children: [
                    Text(
                      value,
                      // "2+" and "1v1" read left to right; "~5 د" follows the language.
                      textDirection: _isArabic.hasMatch(value)
                          ? null
                          : TextDirection.ltr,
                      style: context.matchText.digits.copyWith(
                        fontSize: 22,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: context.matchText.caption.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

final _isArabic = RegExp('[\u0600-\u06FF]');
