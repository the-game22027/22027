import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_chip.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bench of the shown team, small chips side by side so it takes a line or two. While you
/// forge, each chip can be dragged onto a starter of its line or picked with its substitute
/// button; chips of a line that is not open are dimmed.
class ForgedBenchRow extends StatelessWidget {
  const ForgedBenchRow({required this.lineup, this.swap, super.key});

  final ForgedLineup lineup;
  final ForgedBenchSwap? swap;

  @override
  Widget build(BuildContext context) {
    if (lineup.bench.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.forgedBench,
                style: context.matchText.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (swap != null) ...[
                const SizedBox(width: 6),
                const AppIcon(
                  AppIcons.swap,
                  size: 13,
                  color: NightMatchColors.muted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    l10n.forgedBenchHint,
                    style: context.matchText.caption.copyWith(fontSize: 11),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (index, player) in lineup.bench.indexed)
                ForgedBenchChip(
                  bench: ForgedBenchPlayer(
                    player: player,
                    line: lineup.findBenchLineAt(index),
                    role: lineup.findBenchRoleAt(index),
                  ),
                  swap: swap,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
