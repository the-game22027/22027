import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_score.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_team_crest.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The top of a card: a trophy with the match, each team's name and crest around the final
/// score, and how it ended in a pill. None of it can be forged.
class ForgedCardHeader extends StatelessWidget {
  const ForgedCardHeader({
    required this.card,
    required this.marks,
    required this.scoreLabel,
    super.key,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final String scoreLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = context.matchText.caption.copyWith(fontSize: 13);
    final team = context.matchText.label.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.2,
    );
    final ending = [
      if (card.isExtraTime) l10n.forgedExtraTime,
      if (card.shootoutHome != null && card.shootoutAway != null)
        l10n.forgedShootout(card.shootoutHome!, card.shootoutAway!),
    ];
    Widget side(ForgedTeam of, String name) => Expanded(
      child: Row(
        mainAxisAlignment: of == ForgedTeam.home
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        children: [
          if (of == ForgedTeam.away) ...[
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(name, style: team),
              ),
            ),
            const SizedBox(width: 8),
            ForgedTeamCrest(card: card, team: of, size: 34),
          ] else ...[
            ForgedTeamCrest(card: card, team: of, size: 34),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(name, style: team),
              ),
            ),
          ],
        ],
      ),
    );
    return ColoredBox(
      color: NightMatchColors.chalk.withValues(alpha: .07),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppIcon(
                  AppIcons.trophy,
                  size: 15,
                  color: NightMatchColors.muted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(card.title, style: caption),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                side(ForgedTeam.home, card.home.name),
                const SizedBox(width: 10),
                ForgedCardScore(
                  card: card,
                  marks: marks,
                  semanticLabel: scoreLabel,
                ),
                const SizedBox(width: 10),
                side(ForgedTeam.away, card.away.name),
              ],
            ),
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.pitchNight.withValues(alpha: .7),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: NightMatchColors.chalk.withValues(alpha: .25),
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                child: Text(
                  ending.isEmpty ? l10n.forgedFullTime : ending.join(' · '),
                  style: context.matchText.label.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
