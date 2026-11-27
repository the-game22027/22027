import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One game on the play home grid (artboard `PlayHome`): its icon in its world's colour, how many
/// play it, its name and one line. Tapping opens how it plays.
class GameTile extends StatelessWidget {
  const GameTile({required this.gameType, required this.onTap, super.key});

  final GameType gameType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guide = describeGameGuide(gameType, l10n);
    final accent = findGameAccentColor(gameType);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.large),
      side: const BorderSide(color: NightMatchColors.faintLine),
    );
    return Material(
      color: NightMatchColors.card,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: AlignmentDirectional.topEnd.resolve(
                Directionality.of(context),
              ),
              radius: 0.9,
              colors: [
                accent.withValues(alpha: 0.18),
                accent.withValues(alpha: 0),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: NightMatchColors.raised,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        findGameIcon(gameType),
                        size: 22,
                        color: accent,
                      ),
                    ),
                    const Spacer(),
                    // "2+" is a number with a sign: it reads left to right in every language.
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Pill(
                        label: describeGameSeats(findGameSeats(gameType), l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MatchSpacing.medium),
                Text(
                  guide.name,
                  style: context.matchText.label.copyWith(fontSize: 16),
                ),
                const SizedBox(height: MatchSpacing.tiny),
                Text(guide.tagline, style: context.matchText.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
