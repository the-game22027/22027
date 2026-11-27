import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A selectable favourite team option supplied once the backend exposes a teams list.
@immutable
class FavouriteTeamOption {
  const FavouriteTeamOption({required this.id, required this.name});

  final String id;
  final String name;
}

/// Optional favourite-team chips (`PlayerCardSetup.dc.html`).
class FavouriteTeamChips extends StatelessWidget {
  const FavouriteTeamChips({
    required this.teams,
    required this.selectedTeamId,
    required this.onSelected,
    super.key,
  });

  final List<FavouriteTeamOption> teams;
  final String? selectedTeamId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: '${l10n.signInFavouriteTeamLabel} ',
            style: context.matchText.label,
            children: [
              TextSpan(
                text: l10n.signInOptionalTag,
                style: context.matchText.caption.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        Wrap(
          spacing: MatchSpacing.small,
          runSpacing: MatchSpacing.small,
          children: [
            for (final team in teams)
              _TeamChip(
                label: team.name,
                isSelected: team.id == selectedTeamId,
                onTap: () =>
                    onSelected(team.id == selectedTeamId ? null : team.id),
              ),
          ],
        ),
      ],
    );
  }
}

class _TeamChip extends StatelessWidget {
  const _TeamChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      side: BorderSide(
        color: isSelected ? NightMatchColors.amber : NightMatchColors.line,
      ),
    );
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected
            ? NightMatchColors.amber.withValues(alpha: 0.14)
            : NightMatchColors.card,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MatchSizes.touchTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MatchSpacing.medium,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: context.matchText.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? NightMatchColors.amber
                          : NightMatchColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
