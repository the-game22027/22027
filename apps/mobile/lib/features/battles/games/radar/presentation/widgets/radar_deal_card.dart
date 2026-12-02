import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One dealt player (artboard `RadarDeal`): the name, a meta line and three honours. The accent
/// edge marks the card you will hide. Every value is the server's, in your language.
class RadarDealCard extends StatelessWidget {
  const RadarDealCard({
    required this.card,
    required this.isChosen,
    required this.onTap,
    super.key,
  });

  final RadarCard card;
  final bool isChosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = context.matchText.caption.copyWith(fontSize: 11);
    String text(RadarAxis axis) => card.valueOf(axis)?.text ?? '';
    Widget stat(String label, String value, {bool isNumber = true}) =>
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$label '),
              TextSpan(
                text: value,
                style:
                    (isNumber
                            ? context.matchText.digits
                            : context.matchText.caption)
                        .copyWith(
                          fontSize: 11,
                          color: NightMatchColors.ink,
                          fontWeight: isNumber
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
              ),
            ],
          ),
          style: muted,
        );
    return Semantics(
      button: true,
      selected: isChosen,
      label: isChosen
          ? l10n.radarDealChosenCard(card.entity.name)
          : card.entity.name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: isChosen
                ? NightMatchColors.accent.withValues(alpha: 0.08)
                : NightMatchColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isChosen ? NightMatchColors.accent : NightMatchColors.line,
              width: isChosen ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.entity.name,
                      style: context.matchText.headline.copyWith(
                        fontSize: 26,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.radarResultMeta(
                        text(RadarAxis.nation),
                        text(RadarAxis.position),
                        text(RadarAxis.born),
                      ),
                      style: muted.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  stat(l10n.radarCardUcl, text(RadarAxis.ucl)),
                  const SizedBox(height: 2),
                  stat(
                    l10n.radarCardWorldCup,
                    text(RadarAxis.worldCup),
                    isNumber: false,
                  ),
                  const SizedBox(height: 2),
                  stat(l10n.radarCardBallonDor, text(RadarAxis.ballonDor)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
