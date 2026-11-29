import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Horizontal competition filter chips (`الكل`, `أبطال أوروبا`, `المصري`, ...).
class MatchesCompetitionStrip extends StatelessWidget {
  const MatchesCompetitionStrip({
    required this.competitions,
    required this.selectedCompetitionId,
    required this.onSelectCompetition,
    super.key,
  });

  final List<HubCompetition> competitions;
  final String? selectedCompetitionId;
  final ValueChanged<String?> onSelectCompetition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <(String?, String)>[
      (null, l10n.matchesFilterAll),
      for (final comp in competitions) (comp.id, comp.name),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.extraLarge,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: MatchSpacing.small),
            _CompetitionChip(
              label: items[i].$2,
              isSelected: items[i].$1 == selectedCompetitionId,
              onTap: () => onSelectCompetition(items[i].$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompetitionChip extends StatelessWidget {
  const _CompetitionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(
      side: isSelected
          ? BorderSide.none
          : const BorderSide(color: NightMatchColors.line),
    );
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? NightMatchColors.ink : NightMatchColors.raised,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: MatchSpacing.small,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? NightMatchColors.pitchNight
                      : NightMatchColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
