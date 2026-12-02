import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/presentation/widgets/favourite_team_picker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Searchable bottom sheet that filters [teams] live and returns the tapped team's id.
class FavouriteTeamSearchSheet extends StatefulWidget {
  const FavouriteTeamSearchSheet({
    required this.teams,
    required this.selectedTeamId,
    super.key,
  });

  final List<FavouriteTeamOption> teams;
  final String? selectedTeamId;

  @override
  State<FavouriteTeamSearchSheet> createState() =>
      _FavouriteTeamSearchSheetState();
}

class _FavouriteTeamSearchSheetState extends State<FavouriteTeamSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final normalized = _query.trim().toLowerCase();
    final matches = [
      for (final team in widget.teams)
        if (normalized.isEmpty || team.name.toLowerCase().contains(normalized))
          team,
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.large,
          MatchSpacing.screenGutter,
          MediaQuery.viewInsetsOf(context).bottom + MatchSpacing.large,
        ),
        child: SizedBox(
          height: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.signInFavouriteTeamLabel,
                style: context.matchText.title,
              ),
              const SizedBox(height: MatchSpacing.medium),
              TextField(
                key: const Key('favourite-team-search'),
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.signInFavouriteTeamSearchHint,
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: NightMatchColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: MatchSpacing.medium),
              Expanded(
                child: ListView.separated(
                  itemCount: matches.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: MatchSpacing.tiny),
                  itemBuilder: (context, index) {
                    final team = matches[index];
                    final isSelected = team.id == widget.selectedTeamId;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(MatchRadius.medium),
                      ),
                      tileColor: isSelected
                          ? NightMatchColors.raisedHigh
                          : NightMatchColors.raised,
                      title: Text(
                        team.name,
                        style: context.matchText.label.copyWith(
                          color: isSelected
                              ? NightMatchColors.accent
                              : NightMatchColors.ink,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: NightMatchColors.accent,
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(team.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
