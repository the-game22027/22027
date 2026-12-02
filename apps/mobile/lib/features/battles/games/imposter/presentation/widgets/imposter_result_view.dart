import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_reveal.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_result_card.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_result_tabs.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_seats.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_settings.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/spotlight_world.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// After a round (`ImposterResult`): a tab per round, who the imposter was and whether they got
/// away, every vote with each player's points, the last guess, and the imposter's clues.
class ImposterResultView extends StatefulWidget {
  const ImposterResultView({
    required this.battle,
    required this.reveals,
    required this.roomCode,
    required this.isSegmentOver,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final List<ImposterReveal> reveals;
  final String? roomCode;
  final bool isSegmentOver;
  final ValueChanged<String>? onReportQuestion;

  @override
  State<ImposterResultView> createState() => _ImposterResultViewState();
}

class _ImposterResultViewState extends State<ImposterResultView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battle = widget.battle;
    final youId = battle.youParticipantId;
    final shown = (_picked ?? widget.reveals.length - 1).clamp(
      0,
      widget.reveals.length - 1,
    );
    final reveal = widget.reveals[shown];
    final myPoints = reveal.pointsByParticipant[youId] ?? 0;
    final segment = battle.segments
        .where((each) => each.segmentNo == battle.currentSegmentNo)
        .firstOrNull;
    String nameOf(String id) => findImposterName(battle, id, l10n.imposterYou);
    return BattleScaffold(
      world: SpotlightWorld(
        mode: myPoints > 0 ? SpotlightMode.win : SpotlightMode.lose,
        seats: battle.players.length,
        focus: findImposterSeat(battle, reveal.imposterId),
        presence: WorldPresence.faint,
      ),
      bar: RoomBar(
        gameName: describeGameGuide(battle.gameType, l10n).name,
        roundLabel: segment == null
            ? l10n.battleRoundNumber(reveal.roundNo)
            : l10n.imposterRoundLabel(reveal.roundNo, segment.roundCount),
        roomCode: widget.roomCode,
        seats: buildImposterBarSeats(
          battle,
          youLabel: l10n.imposterYou,
          litId: reveal.imposterId,
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.tiny,
          MatchSpacing.screenGutter,
          MatchSpacing.extraLarge + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (widget.reveals.length > 1) ...[
            ImposterResultTabs(
              reveals: widget.reveals,
              shown: shown,
              youId: youId,
              nameOf: nameOf,
              onPick: (index) => setState(() => _picked = index),
            ),
            const SizedBox(height: MatchSpacing.medium),
          ],
          ImposterResultCard(
            reveal: reveal,
            youId: youId,
            nameOf: nameOf,
            guessPoints: ImposterSettings(battle.publicConfig).rightGuessPoints,
          ),
          const SizedBox(height: MatchSpacing.large),
          if (!widget.isSegmentOver)
            Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NightMatchColors.raised,
                borderRadius: BorderRadius.circular(MatchRadius.medium),
                border: Border.all(color: NightMatchColors.line),
              ),
              child: Text(
                l10n.imposterNextRoundSoon,
                style: context.matchText.button,
              ),
            ),
          if (widget.onReportQuestion != null)
            TextButton(
              onPressed: () => widget.onReportQuestion!(reveal.questionId),
              style: TextButton.styleFrom(
                foregroundColor: NightMatchColors.muted,
                minimumSize: const Size.fromHeight(MatchSizes.touchTarget),
              ),
              child: Text(l10n.imposterReportLink),
            ),
        ],
      ),
    );
  }
}
