import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_clue_board.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_clue_cards.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_live_panel.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_role_card.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_seats.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_secret_strip.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_settings.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/spotlight_world.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A round being played (`ImposterPlay`: the role card, the clues in turn, a refused clue, the
/// vote, the reveal and the caught imposter's last guess). Everything shown is the server's.
class ImposterLiveView extends StatelessWidget {
  const ImposterLiveView({
    required this.battle,
    required this.round,
    required this.roomCode,
    required this.isRoleShown,
    required this.onRoleSeen,
    required this.onClue,
    required this.onVote,
    required this.onGuess,
    this.feed,
    super.key,
  });

  final BattleState battle;
  final ImposterRound round;
  final String? roomCode;
  final bool isRoleShown;
  final VoidCallback onRoleSeen;
  final ValueChanged<String> onClue;
  final ValueChanged<String>? onVote;
  final ValueChanged<String> onGuess;
  final (String, ImposterFeedTone)? feed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final settings = ImposterSettings(battle.publicConfig);
    final turn = round.turn;
    final isMyTurn =
        round.phase == ImposterPhase.clues && turn?.participantId == youId;
    final isRevealed = round.imposterId != null;
    final deadline = switch (round.phase) {
      ImposterPhase.clues => turn?.clueDeadlineAt,
      ImposterPhase.voting => round.voteDeadlineAt,
      _ => round.guessDeadlineAt,
    };
    final showRole =
        isRoleShown && round.phase == ImposterPhase.clues && !isMyTurn;
    final isMyGuess = round.phase == ImposterPhase.guessing && round.isImposter;
    final isGood = (round.isCaught ?? false) != round.isImposter;
    final segment = battle.segments
        .where((each) => each.segmentNo == battle.currentSegmentNo)
        .firstOrNull;
    final focusId = isRevealed ? round.imposterId : turn?.participantId;
    return BattleScaffold(
      world: SpotlightWorld(
        mode: showRole
            ? SpotlightMode.calm
            : isRevealed
            ? (isGood ? SpotlightMode.win : SpotlightMode.lose)
            : round.phase == ImposterPhase.voting
            ? SpotlightMode.vote
            : SpotlightMode.clue,
        seats: battle.players.length,
        focus: findImposterSeat(battle, focusId),
        presence: WorldPresence.faint,
      ),
      bar: RoomBar(
        gameName: describeGameGuide(battle.gameType, l10n).name,
        roundLabel: segment == null
            ? l10n.battleRoundNumber(round.roundNo)
            : l10n.imposterRoundLabel(round.roundNo, segment.roundCount),
        roomCode: roomCode,
        seats: buildImposterBarSeats(
          battle,
          youLabel: l10n.imposterYou,
          litId: focusId,
          tickIds: round.phase == ImposterPhase.voting
              ? round.votedParticipantIds
              : const [],
        ),
      ),
      body: ServerClockSelector<int>(
        select: (serverNow) =>
            deadline == null ? 0 : countSecondsLeft(deadline, serverNow),
        builder: (context, seconds) {
          return SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              MatchSpacing.tiny,
              MatchSpacing.screenGutter,
              MatchSpacing.medium,
            ),
            child: showRole
                ? Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      40,
                      16,
                      0,
                    ),
                    child: ImposterRoleCard(
                      isImposter: round.isImposter,
                      secretName: round.secret?.name ?? '',
                      secondsLeft: seconds,
                      onReady: onRoleSeen,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ImposterSecretStrip(
                        isImposter: round.isImposter,
                        secretName: round.secret?.name ?? '',
                        secondsLeft: seconds,
                      ),
                      const SizedBox(height: MatchSpacing.small),
                      ImposterClueBoard(
                        order: round.order,
                        clueRounds: round.clueRounds,
                        clues: round.clues,
                        youId: youId,
                        nameOf: (id) =>
                            findImposterName(battle, id, l10n.imposterYou),
                        avatarUrlOf: (id) => battle.findPlayer(id)?.avatarUrl,
                        headerLine: isRevealed
                            ? l10n.imposterVotesLegend
                            : round.phase == ImposterPhase.voting
                            ? l10n.imposterCluesDone
                            : l10n.imposterClueRoundLine(
                                turn?.clueRound ?? 1,
                                round.clueRounds,
                              ),
                        turn: round.phase == ImposterPhase.clues ? turn : null,
                        imposterId: round.imposterId,
                        votesFor: round.votes == null
                            ? null
                            : (id) => round.votes!.values
                                  .where((target) => target == id)
                                  .length,
                      ),
                      const SizedBox(height: MatchSpacing.small),
                      ImposterLivePanel(
                        battle: battle,
                        round: round,
                        feed: feed,
                        onVote: onVote,
                      ),
                    ],
                  ),
          );
        },
      ),
      answerBar: isMyTurn
          ? AnswerBar(
              prompt: l10n.imposterCluePrompt(round.maxClueLength),
              placeholder: l10n.imposterCluePlaceholder,
              sendLabel: l10n.imposterClueSend,
              deadline: deadline,
              totalTime: settings.clueMs == null
                  ? null
                  : Duration(milliseconds: settings.clueMs!),
              onSubmitted: onClue,
            )
          : isMyGuess
          ? AnswerBar(
              prompt: l10n.imposterGuessPrompt,
              placeholder: l10n.imposterGuessPlaceholder,
              sendLabel: l10n.imposterGuessSend,
              accent: NightMatchColors.wrong,
              deadline: deadline,
              totalTime: settings.guessMs == null
                  ? null
                  : Duration(milliseconds: settings.guessMs!),
              onSubmitted: onGuess,
            )
          : null,
    );
  }
}
