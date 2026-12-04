import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/segmented_tabs.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/features/home/presentation/widgets/details/motm_pick_parts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Who's Man of the Match?" once the lineups are out (`DetailsNextLineups`): a team switch, the
/// starters and the bench as buttons, and save. Before the lineups: `MotmWaitingCard`.
class MotmPickCard extends StatefulWidget {
  const MotmPickCard({
    required this.match,
    required this.lineups,
    required this.draft,
    required this.onPick,
    required this.onSave,
    super.key,
  });

  final HubMatch match;
  final List<HubLineup> lineups;
  final MatchPredictionDraft draft;
  final ValueChanged<String> onPick;
  final VoidCallback onSave;

  @override
  State<MotmPickCard> createState() => _MotmPickCardState();
}

class _MotmPickCardState extends State<MotmPickCard> {
  HubSide _side = HubSide.home;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lineup = widget.lineups
        .where((lineup) => lineup.side == _side)
        .firstOrNull;
    final picked = _pickedName();
    String teamLabel(HubSide side, HubTeam team) {
      final formation = widget.lineups
          .where((lineup) => lineup.side == side)
          .firstOrNull
          ?.formation;
      return formation == null
          ? team.name
          : '${team.name} · ${formatFormation(formation)}';
    }

    return DetailsCard(
      title: l10n.matchDetailsMotmPickTitle,
      trailing: Pill(
        label: l10n.matchDetailsLineupsOut,
        color: NightMatchColors.right,
      ),
      isHighlighted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.matchDetailsMotmRule,
            style: context.matchText.caption.copyWith(
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          SegmentedTabs<HubSide>(
            options: [
              (HubSide.home, teamLabel(HubSide.home, widget.match.homeTeam)),
              (HubSide.away, teamLabel(HubSide.away, widget.match.awayTeam)),
            ],
            selected: _side,
            onSelected: (side) => setState(() => _side = side),
          ),
          if (lineup != null) ...[
            MotmGroupTitle(text: l10n.matchDetailsStarters),
            MotmPlayerGrid(
              players: lineup.starters,
              draft: widget.draft,
              onPick: widget.onPick,
              isBench: false,
            ),
            MotmGroupTitle(text: l10n.matchDetailsBench),
            MotmPlayerGrid(
              players: lineup.bench,
              draft: widget.draft,
              onPick: widget.onPick,
              isBench: true,
            ),
          ],
          const Divider(
            height: MatchSpacing.extraLarge,
            color: NightMatchColors.faintLine,
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  picked == null
                      ? l10n.matchDetailsMotmNoPick
                      : l10n.matchDetailsMotmYourPick(picked),
                  style: context.matchText.label.copyWith(
                    color: picked == null
                        ? NightMatchColors.muted
                        : NightMatchColors.ink,
                  ),
                ),
              ),
              SizedBox(
                width: 120,
                child: widget.draft.isSaved && picked != null
                    ? SecondaryButton(
                        label: l10n.matchDetailsSavedShort,
                        onPressed: null,
                      )
                    : AccentButton(
                        label: l10n.matchDetailsSave,
                        onPressed: picked == null ? null : widget.onSave,
                        isBusy: widget.draft.isSaving,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _pickedName() {
    final id = widget.draft.motmPlayerId;
    for (final lineup in widget.lineups) {
      for (final player in [...lineup.starters, ...lineup.bench]) {
        if (player.playerId == id) return player.name;
      }
    }
    return null;
  }
}
