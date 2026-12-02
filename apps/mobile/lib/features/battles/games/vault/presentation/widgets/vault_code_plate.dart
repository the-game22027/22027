import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_slot_box.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Top code plate on `VaultScreen` (`VaultPlay.dc.html`): code slots, optional
/// leak toast, next-leak line, and server-synced round clock.
class VaultCodePlate extends StatelessWidget {
  const VaultCodePlate({
    required this.values,
    required this.leakedPositions,
    required this.activeSlot,
    required this.isLocked,
    required this.roundClock,
    required this.leakLine,
    required this.onSelectSlot,
    this.latestLeakedPosition,
    super.key,
  });

  final List<String> values;
  final Set<int> leakedPositions;
  final int activeSlot;
  final bool isLocked;
  final String roundClock;
  final String leakLine;
  final ValueChanged<int> onSelectSlot;

  /// 0-based position of the most recently leaked slot when the toast pill shows.
  final int? latestLeakedPosition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plateEdge = isLocked
        ? NightMatchColors.wrong.withValues(alpha: 0.5)
        : NightMatchColors.chalk.withValues(alpha: 0.18);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
          decoration: BoxDecoration(
            color: NightMatchColors.pitchNight.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(MatchRadius.large),
            border: Border.all(color: plateEdge),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  for (var i = 0; i < values.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: VaultSlotBox(
                        index: i,
                        value: values[i],
                        isLeaked: leakedPositions.contains(i),
                        isActive: !isLocked && i == activeSlot,
                        isLocked: isLocked,
                        onTap: leakedPositions.contains(i) || isLocked
                            ? null
                            : () => onSelectSlot(i),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      leakLine,
                      style: context.matchText.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Text(
                    roundClock,
                    style: context.matchText.digits.copyWith(fontSize: 16),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (latestLeakedPosition case final pos?)
          Positioned(
            top: -14,
            child: Semantics(
              liveRegion: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: NightMatchColors.yellowCard,
                  borderRadius: BorderRadius.circular(MatchRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.medium,
                    vertical: MatchSpacing.tiny,
                  ),
                  child: Text(
                    l10n.vaultLeakToast(pos + 1),
                    style: context.matchText.label.copyWith(
                      fontSize: 13,
                      color: NightMatchColors.onAccent,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
