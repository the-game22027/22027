import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_end_parts.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_star_dialog.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// End-of-room screen (`design/preview/project/MeenEnd.dc.html`): standings ranked strictly
/// by stars (equal stars share a place), stats, and fastest catch.
class MeenEndView extends StatelessWidget {
  const MeenEndView({
    required this.battle,
    required this.summary,
    required this.onPlayAnother,
    required this.onBackToRoom,
    this.roomCode,
    super.key,
  });

  final BattleState battle;
  final WhoHoldsEndSummary summary;
  final String? roomCode;
  final VoidCallback onPlayAnother;
  final VoidCallback onBackToRoom;

  List<ParticipantPlacement> _standings() {
    final placements = battle.completion?.placements ?? const [];
    if (placements.isNotEmpty) {
      return [...placements]
        ..sort((a, b) => a.placement.compareTo(b.placement));
    }
    final sorted = [...summary.players]
      ..sort((a, b) => b.stars.compareTo(a.stars));
    return [
      for (final player in sorted)
        ParticipantPlacement(
          participantId: player.participantId,
          placement:
              1 + sorted.where((other) => other.stars > player.stars).length,
          score: player.stars,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final standings = _standings();
    final byId = {for (final p in summary.players) p.participantId: p};
    final myPlacement = standings
        .where((s) => s.participantId == battle.youParticipantId)
        .firstOrNull;
    final reasonText = switch (summary.endReason) {
      'TOO_FEW_PLAYERS' => l10n.whoHoldsEndReasonTooFew,
      'MAX_MATCH_TIME' => l10n.whoHoldsEndReasonMaxTime,
      _ => l10n.whoHoldsEndReasonHost,
    };

    return BattleScaffold(
      world: const MeenWorld(mode: MeenMode.star),
      bar: RoomBar(
        gameName: l10n.playWhoHoldsName,
        roundLabel: l10n.whoHoldsEndRoundLabel,
        roomCode: roomCode,
        seats: buildMeenRoomBarSeats(
          battle,
          youLabel: l10n.battleYou,
          overrideScores: {
            for (final p in summary.players) p.participantId: p.points,
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(MatchSpacing.large),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.whoHoldsEndTitle(myPlacement?.placement ?? 1),
                style: context.matchText.headline.copyWith(
                  fontSize: 36,
                  color: NightMatchColors.yellowCard,
                ),
              ),
              const SizedBox(width: 10),
              const MeenStarMark(size: 26),
              const SizedBox(width: 4),
              Text(
                '${myPlacement?.score ?? 0}',
                style: context.matchText.digits.copyWith(
                  fontSize: 32,
                  color: NightMatchColors.yellowCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            reasonText,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 13),
          ),
          const SizedBox(height: MatchSpacing.large),
          for (final standing in standings) ...[
            MeenStandingRow(
              place: standing.placement,
              name: meenParticipantName(
                battle,
                standing.participantId,
                l10n.battleYou,
              ),
              avatarUrl: battle.findPlayer(standing.participantId)?.avatarUrl,
              stars: standing.score,
              stats: byId[standing.participantId],
              isMe: standing.participantId == battle.youParticipantId,
            ),
            const SizedBox(height: 6),
          ],
          if (summary.fastestCatch != null) ...[
            const SizedBox(height: MatchSpacing.medium),
            MeenFastestCatchCard(
              battle: battle,
              catchInfo: summary.fastestCatch!,
            ),
          ],
        ],
      ),
      answerBar: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.large,
          MatchSpacing.small,
          MatchSpacing.large,
          MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: AccentButton(
                label: l10n.whoHoldsEndPlayAnother,
                onPressed: onPlayAnother,
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: SecondaryButton(
                label: l10n.whoHoldsEndBackToRoom,
                onPressed: onBackToRoom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
