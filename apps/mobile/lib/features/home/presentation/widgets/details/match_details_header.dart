import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/back_icon_button.dart';
import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// The details screen's top line (`DetailsNext*`): back on the start side, the competition and its
/// round in the middle, wrapping onto a second line rather than being cut.
class MatchDetailsHeader extends StatelessWidget {
  const MatchDetailsHeader({this.match, super.key});

  /// Null while the match loads: only the back button shows.
  final HubMatch? match;

  @override
  Widget build(BuildContext context) {
    final match = this.match;
    final round = match?.roundLabel?.trim();
    return Row(
      children: [
        BackIconButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
        const SizedBox(width: MatchSpacing.small),
        Expanded(
          child: match == null
              ? const SizedBox.shrink()
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    NetworkCrest(
                      code: match.competitionName.characters.take(3).toString(),
                      imageUrl: match.competitionEmblemUrl,
                      size: 24,
                      codeColor: NightMatchColors.accent,
                    ),
                    const SizedBox(width: MatchSpacing.small),
                    Flexible(
                      child: Text.rich(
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
                        style: context.matchText.label.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(width: MatchSpacing.small),
        // Mirrors the back button so the title sits in the true middle.
        const SizedBox(width: 44),
      ],
    );
  }
}
