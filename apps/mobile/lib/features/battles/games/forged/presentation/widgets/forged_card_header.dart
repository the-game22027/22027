import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The top of a card (artboard `ForgedPlay`): a lock with the match, the two teams around the
/// final score, and how it ended. None of it can be forged.
class ForgedCardHeader extends StatelessWidget {
  const ForgedCardHeader({required this.card, super.key});

  final ForgedCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = context.matchText.caption.copyWith(fontSize: 11);
    final team = context.matchText.label.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.3,
    );
    final digits = context.matchText.digits.copyWith(fontSize: 26, height: 1);
    final ending = [
      if (card.isExtraTime) l10n.forgedExtraTime,
      if (card.shootoutHome != null && card.shootoutAway != null)
        l10n.forgedShootout(card.shootoutHome!, card.shootoutAway!),
    ];
    return ColoredBox(
      color: NightMatchColors.chalk.withValues(alpha: .06),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppIcon(
                  AppIcons.lockMini,
                  size: 11,
                  color: NightMatchColors.muted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${card.title} · ${ending.isEmpty ? l10n.forgedFullTime : ending.join(' · ')}',
                      style: caption,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(card.home.name, style: team),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: NightMatchColors.pitchNight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${card.homeGoals}', style: digits),
                      const SizedBox(width: 8),
                      Text(
                        '-',
                        style: digits.copyWith(color: NightMatchColors.muted),
                      ),
                      const SizedBox(width: 8),
                      Text('${card.awayGoals}', style: digits),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(card.away.name, style: team),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
