import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_labels.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «الكشّاف» (artboard `RadarHunt`): a pill that spends your scout, then says it is spent and
/// shows the one tile the server revealed. [onUseScout] is null when you have none left.
class RadarScoutRow extends StatelessWidget {
  const RadarScoutRow({
    required this.scoutsLeft,
    required this.scout,
    required this.onUseScout,
    super.key,
  });

  final int scoutsLeft;
  final RadarScout? scout;
  final VoidCallback? onUseScout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canUse = scoutsLeft > 0 && onUseScout != null;
    return Row(
      children: [
        GestureDetector(
          onTap: canUse ? onUseScout : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 34,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: canUse ? NightMatchColors.accent : NightMatchColors.line,
              ),
            ),
            child: Text(
              canUse ? l10n.radarScoutReady : l10n.radarScoutUsed,
              style: context.matchText.caption.copyWith(
                fontSize: 13,
                color: canUse ? NightMatchColors.ink : NightMatchColors.muted,
              ),
            ),
          ),
        ),
        if (scout != null) ...[
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: NightMatchColors.raisedHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              l10n.radarScoutChip(
                describeRadarAxis(scout!.axis, l10n),
                scout!.value.text,
              ),
              style: context.matchText.label.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: NightMatchColors.floodlight,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
