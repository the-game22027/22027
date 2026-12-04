import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/motm_player_button.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Starters" / "Bench" above a group of the picker.
class MotmGroupTitle extends StatelessWidget {
  const MotmGroupTitle({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: MatchSpacing.large,
      bottom: MatchSpacing.small,
    ),
    child: Text(
      text,
      style: context.matchText.label.copyWith(
        fontSize: 13,
        color: NightMatchColors.chalk,
      ),
    ),
  );
}

/// Four players a row, each a [MotmPlayerButton].
class MotmPlayerGrid extends StatelessWidget {
  const MotmPlayerGrid({
    required this.players,
    required this.draft,
    required this.onPick,
    required this.isBench,
    super.key,
  });

  final List<HubLineupPlayer> players;
  final MatchPredictionDraft draft;
  final ValueChanged<String> onPick;
  final bool isBench;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - 3 * MatchSpacing.small) / 4;
      return Wrap(
        spacing: MatchSpacing.small,
        runSpacing: MatchSpacing.small,
        children: [
          for (final player in players)
            SizedBox(
              width: width,
              child: MotmPlayerButton(
                player: player,
                isBench: isBench,
                isPicked: draft.motmPlayerId == player.playerId,
                onPressed: () => onPick(player.playerId),
              ),
            ),
        ],
      );
    },
  );
}

/// The MOTM pick before the lineups are out: what it is and when it opens.
class MotmWaitingCard extends StatelessWidget {
  const MotmWaitingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DetailsCard(
      title: l10n.matchDetailsMotmTitle,
      child: Text(
        l10n.matchDetailsMotmWaiting,
        style: context.matchText.caption.copyWith(fontSize: 12, height: 1.5),
      ),
    );
  }
}
