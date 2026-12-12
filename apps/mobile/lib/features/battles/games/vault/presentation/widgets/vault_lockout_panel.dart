import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Red-card lockout panel covering the keypad while locked (`VaultLocked.dc.html`).
class VaultLockoutPanel extends StatelessWidget {
  const VaultLockoutPanel({required this.secondsLeft, super.key});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
      decoration: BoxDecoration(
        color: NightMatchColors.pitchNight.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(MatchRadius.card),
        border: Border.all(
          color: NightMatchColors.wrong.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.rotate(
            angle: -0.17,
            child: Container(
              width: 22,
              height: 30,
              decoration: BoxDecoration(
                color: NightMatchColors.wrong,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.vaultLockedTitle,
            style: context.matchText.headline.copyWith(fontSize: 28),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          // Each second lands with a small beat.
          PopIn(
            key: ValueKey(secondsLeft),
            fromScale: 1.3,
            overshootScale: 0.94,
            duration: const Duration(milliseconds: 260),
            child: Text(
              '$secondsLeft',
              style: context.matchText.digits.copyWith(
                fontSize: 44,
                height: 1,
                color: NightMatchColors.wrong,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.vaultLockedHint,
            style: context.matchText.caption.copyWith(fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
