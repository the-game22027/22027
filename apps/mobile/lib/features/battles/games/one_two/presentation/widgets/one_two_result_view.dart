import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_reveal.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_result_card.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_result_tabs.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/rally_pitch_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// After a rally (`OneTwoResult`): who dropped it, the rallies won so far, and the rally with its
/// evidence. One tab per finished rally; the server starts the next one, nothing to tap.
class OneTwoResultView extends StatefulWidget {
  const OneTwoResultView({
    required this.battle,
    required this.reveals,
    required this.isSegmentOver,
    this.missedEntityByRound = const {},
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final List<OneTwoReveal> reveals;
  final bool isSegmentOver;
  final Map<int, EntityRef> missedEntityByRound;
  final ValueChanged<String>? onReportQuestion;

  @override
  State<OneTwoResultView> createState() => _OneTwoResultViewState();
}

class _OneTwoResultViewState extends State<OneTwoResultView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battle = widget.battle;
    final reveals = widget.reveals;
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    // A new rally's reveal moves the view to it.
    final shown = (_picked ?? reveals.length - 1).clamp(0, reveals.length - 1);
    final reveal = reveals[shown];
    final upToShown = reveals.take(shown + 1);
    int countWins(String id) =>
        upToShown.where((each) => each.winnerIds.contains(id)).length;
    final mine = countWins(youId);
    final theirs = countWins(rival?.participantId ?? '');
    final isNoWinner = reveal.winnerIds.isEmpty;
    final isWon = reveal.winnerIds.contains(youId);
    final target = battle.publicConfig['targetScore'];
    final accent = isNoWinner
        ? NightMatchColors.ink
        : isWon
        ? NightMatchColors.right
        : NightMatchColors.wrong;
    return BattleScaffold(
      world: RallyPitchWorld(
        mode: isNoWinner
            ? RallyMode.calm
            : isWon
            ? RallyMode.win
            : RallyMode.missed,
        passes: reveal.chain.length,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(
        battle: battle,
        roundLabel: target is num
            ? l10n.oneTwoRoundLabel(reveal.roundNo, target.toInt())
            : null,
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.tiny,
          MatchSpacing.screenGutter,
          MatchSpacing.extraLarge + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (reveals.length > 1) ...[
            OneTwoResultTabs(
              roundNumbers: [for (final each in reveals) each.roundNo],
              shown: shown,
              onPick: (index) => setState(() => _picked = index),
            ),
            const SizedBox(height: MatchSpacing.medium),
          ],
          Semantics(
            liveRegion: true,
            child: Text(
              describeRallyHeadline(
                reveal,
                youId: youId,
                rivalName: rivalName,
                l10n: l10n,
              ),
              textAlign: TextAlign.center,
              style: context.matchText.headline.copyWith(
                fontSize: 36,
                height: 1.1,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            describeRallySummary(
              reveal,
              youId: youId,
              rivalName: rivalName,
              l10n: l10n,
            ),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            describeRallyScore(
              mine: mine,
              theirs: theirs,
              target: target is num ? target.toInt() : null,
              wasNoWinner: isNoWinner,
              rivalName: rivalName,
              l10n: l10n,
            ),
            textAlign: TextAlign.center,
            style: context.matchText.digits.copyWith(
              fontSize: 20,
              color: isWon ? NightMatchColors.accent : NightMatchColors.muted,
            ),
          ),
          const SizedBox(height: MatchSpacing.large),
          OneTwoResultCard(
            reveal: reveal,
            youId: youId,
            rivalName: rivalName,
            missedEntity: widget.missedEntityByRound[reveal.roundNo],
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
                l10n.oneTwoNextRallySoon,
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
              child: Text(l10n.oneTwoReportLink),
            ),
        ],
      ),
    );
  }
}
