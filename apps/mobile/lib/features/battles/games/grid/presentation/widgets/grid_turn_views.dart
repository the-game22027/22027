import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Top turn status bar (`GridMyTurn.dc.html` & `GridRivalMissed.dc.html`).
class GridTurnHeader extends StatelessWidget {
  const GridTurnHeader({
    required this.isMyTurn,
    required this.rivalName,
    this.deadline,
    super.key,
  });

  final bool isMyTurn;
  final String rivalName;
  final DateTime? deadline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (isMyTurn) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: NightMatchColors.accent,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Text(
              l10n.gridMyTurnPill,
              style: context.matchText.label.copyWith(
                color: NightMatchColors.onAccent,
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Flexible(
            child: Text(
              l10n.gridMyTurnHint,
              textAlign: TextAlign.end,
              style: context.matchText.caption.copyWith(fontSize: 13),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.raised,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: NightMatchColors.rival,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.gridRivalTurnPill(rivalName),
                style: context.matchText.label.copyWith(
                  color: NightMatchColors.rival,
                ),
              ),
            ],
          ),
        ),
        if (deadline != null)
          ServerClockTicker(
            builder: (context, now) {
              final secs = math.max(0, deadline!.difference(now).inSeconds);
              final mm = (secs ~/ 60).toString().padLeft(2, '0');
              final ss = (secs % 60).toString().padLeft(2, '0');
              return Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '$mm:$ss',
                  style: context.matchText.digits.copyWith(
                    fontSize: 20,
                    color: NightMatchColors.rival,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
