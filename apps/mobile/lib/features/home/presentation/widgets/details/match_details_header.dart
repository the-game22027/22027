import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/back_icon_button.dart';
import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/home/domain/models/competition_badge_code.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// The details screen's top line (`DetailsNext*`): only the back button, so nothing sits beside it
/// or over it.
class MatchDetailsHeader extends StatelessWidget {
  const MatchDetailsHeader({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: BackIconButton(
      onPressed: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.home),
    ),
  );
}

/// The competition and its round on one line in a glass card, above the hero.
/// A long name shrinks to fit; it is never cut.
class MatchLeagueCard extends StatelessWidget {
  const MatchLeagueCard({required this.match, super.key});

  final HubMatch match;

  @override
  Widget build(BuildContext context) {
    final round = match.roundLabel?.trim();
    return Center(
      child: GlassEdge(
        borderRadius: BorderRadius.circular(MatchRadius.large),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MatchSpacing.medium,
            vertical: MatchSpacing.small,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NetworkCrest(
                  code: resolveCompetitionBadge(
                    competitionName: match.competitionName,
                  ),
                  imageUrl: match.competitionEmblemUrl,
                  size: 24,
                  codeColor: NightMatchColors.accent,
                ),
                const SizedBox(width: MatchSpacing.small),
                Text.rich(
                  TextSpan(
                    text: match.competitionName,
                    children: [
                      if (round != null && round.isNotEmpty)
                        TextSpan(
                          text: ' · $round',
                          style: context.matchText.caption.copyWith(
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  style: context.matchText.label.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
