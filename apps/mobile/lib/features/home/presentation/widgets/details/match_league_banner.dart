import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// Full-width centered competition emblem, full name and round above the hero. Never ellipsizes.
class MatchLeagueBanner extends StatelessWidget {
  const MatchLeagueBanner({required this.match, super.key});

  final HubMatch match;

  @override
  Widget build(BuildContext context) {
    final round = match.roundLabel?.trim();
    final hasImage = match.competitionEmblemUrl?.trim().isNotEmpty ?? false;
    final emblem = NetworkCrest(
      code: match.competitionName.characters.take(3).toString(),
      imageUrl: match.competitionEmblemUrl,
      size: 22,
      codeColor: NightMatchColors.accent,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.card.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: MatchSpacing.small - 1,
        ),
        child: Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: MatchSpacing.small,
                  ),
                  child: hasImage
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            color: NightMatchColors.chalk.withValues(
                              alpha: 0.92,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: emblem,
                          ),
                        )
                      : emblem,
                ),
              ),
              TextSpan(
                text: match.competitionName,
                style: context.matchText.label.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (round != null && round.isNotEmpty)
                TextSpan(
                  text: ' · $round',
                  style: context.matchText.caption.copyWith(fontSize: 12.5),
                ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
