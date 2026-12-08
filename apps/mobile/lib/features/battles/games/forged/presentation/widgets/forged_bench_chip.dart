import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One bench player: his name, and while you forge a small substitute button. Drag the chip onto
/// a starter of his line to bring him on. Dimmed when his line is not the open one.
class ForgedBenchChip extends StatelessWidget {
  const ForgedBenchChip({required this.bench, required this.swap, super.key});

  final ForgedBenchPlayer bench;
  final ForgedBenchSwap? swap;

  @override
  Widget build(BuildContext context) {
    final swap = this.swap;
    final canMove = swap != null;
    final isOpen =
        swap == null ||
        (swap.armbandSide == null && swap.isLineOpen(bench.line));
    final isPicked = swap?.picked?.player.entityId == bench.player.entityId;
    final chip = _look(context, isPicked: isPicked, canMove: canMove);
    if (!canMove) return chip;
    final enabled = isOpen;
    final pressable = Semantics(
      button: true,
      enabled: enabled,
      label: AppLocalizations.of(context).forgedSubstitute(bench.player.name),
      excludeSemantics: true,
      child: PressableSurface(
        onTap: enabled ? () => swap.onPickBench(bench) : null,
        borderRadius: BorderRadius.circular(999),
        child: chip,
      ),
    );
    return Opacity(
      opacity: enabled ? 1 : .32,
      child: enabled
          ? Draggable<ForgedBenchPlayer>(
              data: bench,
              feedback: Material(
                type: MaterialType.transparency,
                child: Directionality(
                  textDirection: Directionality.of(context),
                  child: _look(context, isPicked: true, canMove: true),
                ),
              ),
              childWhenDragging: Opacity(opacity: .35, child: chip),
              child: pressable,
            )
          : pressable,
    );
  }

  Widget _look(
    BuildContext context, {
    required bool isPicked,
    required bool canMove,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 32),
    padding: EdgeInsetsDirectional.fromSTEB(10, 3, canMove ? 4 : 10, 3),
    decoration: BoxDecoration(
      color: isPicked
          ? NightMatchColors.accent.withValues(alpha: .18)
          : NightMatchColors.chalk.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(
        color: isPicked
            ? NightMatchColors.accent
            : NightMatchColors.chalk.withValues(alpha: .18),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bench.shortRole case final role?) ...[
          Text(
            role,
            style: context.matchText.digits.copyWith(
              fontSize: 11,
              color: isPicked
                  ? NightMatchColors.accent
                  : NightMatchColors.muted,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          bench.player.name,
          style: context.matchText.label.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: isPicked ? NightMatchColors.accent : NightMatchColors.chalk,
          ),
        ),
        if (canMove) ...[
          const SizedBox(width: 6),
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPicked
                  ? NightMatchColors.accent
                  : NightMatchColors.chalk.withValues(alpha: .12),
            ),
            child: AppIcon(
              AppIcons.swap,
              size: 13,
              color: isPicked
                  ? NightMatchColors.onAccent
                  : NightMatchColors.ink,
            ),
          ),
        ],
      ],
    ),
  );
}
