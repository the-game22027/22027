import 'package:flutter/material.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';

/// Behind the setup: the night with the game's colour glowing at the top. The world never moves:
/// the page scrolls over it. The game's scene is not here; it is the first thing of the page
/// ([GameSetupScene]) and scrolls with it.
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
      child: const SizedBox.expand(),
    ),
  );
}

/// The game's scene (its word playing the game) at the top of the page, with no card around it:
/// it scrolls with the page and melts into the night at its foot instead of ending on a line.
class GameSetupScene extends StatelessWidget {
  const GameSetupScene({required this.gameType, super.key});

  final GameType gameType;

  static const height = 202.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ShaderMask(
      blendMode: BlendMode.dstIn,
      // Only the mask's opacity counts, not its colour.
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          NightMatchColors.ink,
          NightMatchColors.ink.withValues(alpha: 0),
        ],
        stops: const [0.6, 1],
      ).createShader(bounds),
      child: GameArt(gameType: gameType, hasGround: false),
    ),
  );
}

/// Who the game is: its name in the app's language, then one line, both on the start side.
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
        ExcludeSemantics(
          child: Text(
            name,
            textAlign: TextAlign.start,
            style: context.matchText.title.copyWith(fontSize: 26),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tagline,
          textAlign: TextAlign.start,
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
