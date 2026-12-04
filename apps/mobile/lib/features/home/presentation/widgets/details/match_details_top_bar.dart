import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/back_icon_button.dart';
import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// Back button, league emblem and "League · Round" above the hero (`DetailsNext*` artboards).
class MatchDetailsTopBar extends StatelessWidget {
  const MatchDetailsTopBar({this.match, super.key});

  /// Null while the match loads: only the back button shows.
  final HubMatch? match;

  @override
  Widget build(BuildContext context) {
    final match = this.match;
    final round = match?.roundLabel?.trim();
    final title = match == null
        ? ''
        : (round != null && round.isNotEmpty
              ? '${match.competitionName} · $round'
              : match.competitionName);
    return Row(
      children: [
        BackIconButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (match != null) ...[
                NetworkCrest(
                  code: match.competitionName.characters.take(3).toString(),
                  imageUrl: match.competitionEmblemUrl,
                  size: 24,
                  codeColor: NightMatchColors.accent,
                ),
                const SizedBox(width: MatchSpacing.small),
              ],
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.caption.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox.square(dimension: MatchSizes.touchTarget),
      ],
    );
  }
}
