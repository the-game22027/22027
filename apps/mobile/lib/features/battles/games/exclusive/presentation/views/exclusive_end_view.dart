import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_room_summary.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_config.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_moments_card.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_panel.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_seats.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_standing_tile.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/stage_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The room's result (artboard `ExclusiveEnd`): who won, everyone's place and points, and the
/// room's best moments. The places come from `battle:completed`; the counts from the reveals.
class ExclusiveEndView extends StatelessWidget {
  const ExclusiveEndView({
    required this.battle,
    required this.summary,
    required this.onPlayAnother,
    required this.onBackToRoom,
    this.roomCode,
    super.key,
  });

  final BattleState battle;
  final ExclusiveRoomSummary summary;
  final String? roomCode;
  final VoidCallback onPlayAnother;
  final VoidCallback onBackToRoom;

  List<ParticipantPlacement> _listStandings() {
    final placements = battle.completion?.placements ?? const [];
    if (placements.isNotEmpty) {
      return [...placements]
        ..sort((a, b) => a.placement.compareTo(b.placement));
    }
    final byScore = battle.scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final (index, entry) in byScore.indexed)
        ParticipantPlacement(
          participantId: entry.key,
          placement: index + 1,
          score: entry.value,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final standings = _listStandings();
    final winnerId = standings.firstOrNull?.participantId ?? '';
    final (title, color) = switch (battle.completion?.yourOutcome) {
      BattleOutcome.win => (l10n.exclusiveEndWon, NightMatchColors.right),
      BattleOutcome.draw => (l10n.battleDrawTitle, NightMatchColors.ink),
      _ => (
        l10n.exclusiveEndWonBy(
          findNameOfParticipant(battle, winnerId, l10n.battleYou),
        ),
        NightMatchColors.ink,
      ),
    };
    return BattleScaffold(
      world: const StageWorld(mode: StageMode.win),
      bar: RoomBar(
        gameName: l10n.playExclusiveName,
        roundLabel: l10n.exclusiveEndRoundLabel,
        roomCode: roomCode,
        seats: buildRoomBarSeats(battle, youLabel: l10n.battleYou),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.matchText.headline.copyWith(
              fontSize: 34,
              color: color,
            ),
          ),
          Text(
            l10n.exclusiveEndSubtitle(
              readExclusiveCount(battle.publicConfig, 'roundCount') ??
                  battle.finishedRounds.length,
            ),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 13),
          ),
          const SizedBox(height: MatchSpacing.large),
          for (final standing in standings) ...[
            ExclusiveStandingTile(
              place: standing.placement,
              name: findNameOfParticipant(
                battle,
                standing.participantId,
                l10n.battleYou,
              ),
              points: standing.score,
              detail: describeStandingDetail(
                summary,
                standing.participantId,
                l10n,
              ),
              isMe: standing.participantId == battle.youParticipantId,
            ),
            const SizedBox(height: MatchSpacing.small),
          ],
          ExclusiveMomentsCard(
            summary: summary,
            readerName: switch (summary.bestReaderId) {
              final id? => findNameOfParticipant(battle, id, l10n.battleYou),
              null => null,
            },
          ),
        ],
      ),
      answerBar: ExclusivePanelFrame(
        child: Row(
          children: [
            Expanded(
              child: AmberButton(
                label: l10n.exclusiveEndPlayAnother,
                onPressed: onPlayAnother,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SecondaryButton(
                label: l10n.exclusiveEndBackToRoom,
                onPressed: onBackToRoom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
