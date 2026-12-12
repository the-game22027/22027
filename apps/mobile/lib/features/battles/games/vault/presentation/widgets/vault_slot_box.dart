import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_slot_motion.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Single numeric slot tile inside `VaultCodePlate`.
class VaultSlotBox extends StatelessWidget {
  const VaultSlotBox({
    required this.index,
    required this.value,
    required this.isLeaked,
    required this.isActive,
    required this.isLocked,
    required this.onTap,
    super.key,
  });

  final int index;
  final String value;
  final bool isLeaked;
  final bool isActive;
  final bool isLocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (edge, width) = isLocked
        ? (NightMatchColors.wrong.withValues(alpha: 0.6), 1.5)
        : isActive
        ? (NightMatchColors.accent, 2.0)
        : isLeaked
        ? (NightMatchColors.yellowCard, 1.5)
        : (NightMatchColors.line, 1.0);
    final badgeStyle = context.matchText.caption.copyWith(
      fontSize: 10,
      height: 1.1,
      color: NightMatchColors.yellowCard,
    );
    final digitColor = isLeaked
        ? NightMatchColors.ink
        : NightMatchColors.accent;

    return Material(
      color: NightMatchColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        side: BorderSide(color: edge, width: width),
      ),
      child: InkWell(
        key: Key('vault-slot-$index'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 13,
                  child: isLeaked
                      ? Text(l10n.vaultLeakBadge, style: badgeStyle)
                      : null,
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      // The number rolls in; the slot I type in shows a blinking cursor.
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        textDirection: TextDirection.ltr,
                        children: [
                          VaultRollingNumber(
                            value: value,
                            style: context.matchText.digits.copyWith(
                              fontSize: 38,
                              height: 1,
                              color: digitColor,
                            ),
                          ),
                          if (isActive) ...[
                            const SizedBox(width: 2),
                            const VaultBlinkingCursor(height: 32),
                          ],
                        ],
                      ),
                    ),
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
