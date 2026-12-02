import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/presentation/widgets/favourite_team_search_sheet.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A selectable favourite team option supplied once the backend exposes a teams list.
@immutable
class FavouriteTeamOption {
  const FavouriteTeamOption({required this.id, required this.name});

  final String id;
  final String name;
}

/// Searchable Night match club selector: displays the chosen club or a search prompt, and opens
/// [FavouriteTeamSearchSheet] to search and pick from [teams].
class FavouriteTeamPicker extends StatelessWidget {
  const FavouriteTeamPicker({
    required this.teams,
    required this.selectedTeamId,
    required this.onSelected,
    super.key,
  });

  final List<FavouriteTeamOption> teams;
  final String? selectedTeamId;
  final ValueChanged<String?> onSelected;

  Future<void> _openPickerSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NightMatchColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MatchRadius.sheet),
        ),
      ),
      builder: (_) => FavouriteTeamSearchSheet(
        teams: teams,
        selectedTeamId: selectedTeamId,
      ),
    );
    if (picked != null) onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedTeam = teams
        .where((team) => team.id == selectedTeamId)
        .firstOrNull;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      side: BorderSide(
        color: selectedTeam != null
            ? NightMatchColors.accent
            : NightMatchColors.line,
        width: 1.5,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
        Material(
          color: NightMatchColors.raised,
          shape: shape,
          child: InkWell(
            key: const Key('favourite-team-picker'),
            onTap: () => _openPickerSheet(context),
            customBorder: shape,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: MatchSizes.buttonHeight,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MatchSpacing.medium,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: selectedTeam != null
                          ? NightMatchColors.accent
                          : NightMatchColors.muted,
                    ),
                    const SizedBox(width: MatchSpacing.small),
                    Expanded(
                      child: Text(
                        selectedTeam?.name ??
                            l10n.signInFavouriteTeamPlaceholder,
                        style: context.matchText.body.copyWith(
                          color: selectedTeam != null
                              ? NightMatchColors.ink
                              : NightMatchColors.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (selectedTeam != null)
                      IconButton(
                        key: const Key('clear-favourite-team'),
                        onPressed: () => onSelected(null),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: NightMatchColors.muted,
                        ),
                      )
                    else
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: NightMatchColors.muted,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
