import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_team_crest.dart';

/// A pill switch between the two teams' line-ups.
class ForgedTeamSwitch extends StatelessWidget {
  const ForgedTeamSwitch({
    required this.card,
    required this.shownTeam,
    required this.onShowTeam,
    super.key,
  });

  final ForgedCard card;
  final ForgedTeam shownTeam;
  final ValueChanged<ForgedTeam> onShowTeam;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: NightMatchColors.chalk.withValues(alpha: .22)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (final team in ForgedTeam.values)
            Expanded(
              child: Semantics(
                selected: team == shownTeam,
                button: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: team == shownTeam
                        ? NightMatchColors.chalk.withValues(alpha: .16)
                        : null,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: PressableSurface(
                    onTap: () => onShowTeam(team),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 42),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ForgedTeamCrest(card: card, team: team, size: 24),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                team == ForgedTeam.home
                                    ? card.home.name
                                    : card.away.name,
                                style: context.matchText.label.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: team == shownTeam
                                      ? NightMatchColors.ink
                                      : NightMatchColors.muted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
