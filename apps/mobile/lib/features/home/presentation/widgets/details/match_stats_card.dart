import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "The numbers": possession, shots, shots on target, corners, each as a split bar.
class MatchStatsCard extends StatelessWidget {
  const MatchStatsCard({required this.stats, required this.isLive, super.key});

  final List<HubTeamStat> stats;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DetailsCard(
      title: isLive
          ? l10n.matchDetailsStatsLiveTitle
          : l10n.matchDetailsStatsTitle,
      child: Column(
        children: [
          for (final stat in stats)
            Padding(
              padding: const EdgeInsets.only(bottom: MatchSpacing.medium),
              child: _StatRow(
                stat: stat,
                label: formatStatLabel(stat.key, l10n),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.stat, required this.label});

  final HubTeamStat stat;
  final String label;

  @override
  Widget build(BuildContext context) {
    final total = stat.home + stat.away;
    final homeShare = total == 0
        ? 1
        : (stat.home / total * 100).round().clamp(1, 99);
    final digits = context.matchText.digits.copyWith(fontSize: 16);
    return Column(
      children: [
        Row(
          children: [
            Text(
              formatStatValue(stat.key, stat.home),
              style: digits.copyWith(color: NightMatchColors.accent),
            ),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
            ),
            Text(
              formatStatValue(stat.key, stat.away),
              style: digits.copyWith(color: NightMatchColors.rival),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: SizedBox(
            height: 6,
            child: Row(
              children: [
                _Bar(
                  flex: total == 0 ? 1 : homeShare,
                  color: NightMatchColors.accent,
                ),
                const SizedBox(width: 3),
                _Bar(
                  flex: total == 0 ? 1 : 100 - homeShare,
                  color: NightMatchColors.rival,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.flex, required this.color});

  final int flex;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}
