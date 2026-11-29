import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/matches_competition_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Opens the league sheet (`CompetitionSheet`). Returns the chosen competition ids (empty = all)
/// when the player applies, or null when the sheet is dismissed.
Future<Set<String>?> showMatchesCompetitionSheet(
  BuildContext context, {
  required List<HubCompetition> competitions,
  required Map<String, int> matchesPerCompetition,
  required Set<String> chosen,
}) => showModalBottomSheet<Set<String>>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: NightMatchColors.studioNight.withValues(alpha: 0.62),
  builder: (context) => _CompetitionSheet(
    competitions: competitions,
    matchesPerCompetition: matchesPerCompetition,
    chosen: chosen,
  ),
);

class _CompetitionSheet extends StatefulWidget {
  const _CompetitionSheet({
    required this.competitions,
    required this.matchesPerCompetition,
    required this.chosen,
  });

  final List<HubCompetition> competitions;
  final Map<String, int> matchesPerCompetition;
  final Set<String> chosen;

  @override
  State<_CompetitionSheet> createState() => _CompetitionSheetState();
}

class _CompetitionSheetState extends State<_CompetitionSheet> {
  static const _applyButtonHeight = 48.0;

  /// The share of the screen the sheet takes; the leagues get what the title and button leave.
  static const _sheetHeightShare = 0.7;

  late final Set<String> _chosen = {...widget.chosen};

  void _toggle(String id) => setState(
    () => _chosen.contains(id) ? _chosen.remove(id) : _chosen.add(id),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.matchText;
    final applyLabel = switch (_chosen.length) {
      0 => l10n.matchesSheetApplyAll,
      1 => l10n.matchesSheetApplyOne,
      final count => l10n.matchesSheetApplyMany(count),
    };
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MatchRadius.sheet),
        ),
        border: Border(top: BorderSide(color: NightMatchColors.line)),
      ),
      child: SafeArea(
        // A fixed height, most of the screen: the leagues scroll inside it while the title and
        // the apply button stay (PO, 2026-11-30).
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * _sheetHeightShare,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const SizedBox(width: 40, height: 4),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.matchesSheetTitle,
                      style: text.headline.copyWith(fontSize: 26),
                    ),
                    TextButton(
                      onPressed: () => setState(_chosen.clear),
                      child: Text(l10n.matchesSheetClear),
                    ),
                  ],
                ),
                Text(l10n.matchesSheetHint, style: text.caption),
                const SizedBox(height: MatchSpacing.medium),
                // Only the leagues scroll; the apply button stays under them, in a small box.
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: widget.competitions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final competition = widget.competitions[index];
                      return CompetitionSheetRow(
                        competition: competition,
                        matchCount:
                            widget.matchesPerCompetition[competition.id] ?? 0,
                        isChosen: _chosen.contains(competition.id),
                        onTap: () => _toggle(competition.id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: MatchSpacing.medium),
                SizedBox(
                  height: _applyButtonHeight,
                  child: Material(
                    color: NightMatchColors.amber,
                    borderRadius: BorderRadius.circular(MatchRadius.medium),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(MatchRadius.medium),
                      onTap: () => Navigator.of(context).pop(_chosen),
                      child: Center(
                        child: Text(
                          applyLabel,
                          style: text.button.copyWith(
                            color: NightMatchColors.onAmber,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: MatchSpacing.medium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
