import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_ball_card.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_offer_cards.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_pass_cards.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_recent_chain.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_status_strip.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/rally_pitch_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A rally being played (`OneTwoPlay`: opening, your pass, the rival's pass, your return, the
/// rival's return), and the moment after a miss until the server's reveal arrives.
class OneTwoLiveView extends StatelessWidget {
  const OneTwoLiveView({
    required this.battle,
    required this.round,
    required this.onPass,
    required this.onAnswer,
    super.key,
  });

  final BattleState battle;
  final OneTwoRound round;

  /// Null while a pass is being sent.
  final ValueChanged<String>? onPass;
  final ValueChanged<String> onAnswer;

  OneTwoTurn _findTurn(String youId) => switch (round.phase) {
    OneTwoPhase.closed => OneTwoTurn.done,
    OneTwoPhase.picking when round.passerId == youId => OneTwoTurn.myPass,
    OneTwoPhase.picking => OneTwoTurn.rivalPass,
    OneTwoPhase.answering when round.passerId == youId =>
      OneTwoTurn.rivalReceive,
    OneTwoPhase.answering => OneTwoTurn.myReceive,
  };

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, serverNow) {
      final l10n = AppLocalizations.of(context);
      final youId = battle.youParticipantId;
      final rivalName = findRivalPlayer(battle)?.displayName ?? '';
      final turn = _findTurn(youId);
      final deadline = round.deadline;
      final target = battle.publicConfig['targetScore'];
      final answerMs = battle.publicConfig['answerMs'];
      final question = describePassQuestion(
        round.passType ?? '',
        round.ball.name,
        l10n,
      );
      final mode = switch (turn) {
        OneTwoTurn.myPass => RallyMode.iPass,
        OneTwoTurn.rivalPass => RallyMode.rivalPass,
        OneTwoTurn.myReceive => RallyMode.iReceive,
        OneTwoTurn.rivalReceive => RallyMode.rivalReceive,
        OneTwoTurn.done when round.missedParticipantId == youId =>
          RallyMode.missed,
        OneTwoTurn.done => RallyMode.win,
      };
      return BattleScaffold(
        world: RallyPitchWorld(
          mode: mode,
          passes: round.chain.length,
          presence: WorldPresence.faint,
        ),
        bar: BattleBarOfState(
          battle: battle,
          roundLabel: target is num
              ? l10n.oneTwoRoundLabel(round.roundNo, target.toInt())
              : null,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.screenGutter,
            MatchSpacing.tiny,
            MatchSpacing.screenGutter,
            MatchSpacing.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OneTwoStatusStrip(
                turn: turn,
                rivalName: rivalName,
                passNo: round.chain.length + 1,
                burnedCount: round.burned.length,
                secondsLeft: deadline == null
                    ? 0
                    : countSecondsLeft(deadline, serverNow),
              ),
              const SizedBox(height: MatchSpacing.small),
              OneTwoBallCard(
                round: round,
                youId: youId,
                rivalName: rivalName,
                isBallMine:
                    turn == OneTwoTurn.myPass || turn == OneTwoTurn.myReceive,
              ),
              const SizedBox(height: MatchSpacing.small),
              OneTwoRecentChain(
                round: round,
                youId: youId,
                rivalName: rivalName,
              ),
              const SizedBox(height: MatchSpacing.large),
              switch (turn) {
                OneTwoTurn.myPass => OneTwoOfferPicker(
                  offer: round.offer,
                  ballName: round.ball.name,
                  rivalName: rivalName,
                  onPass: onPass,
                ),
                OneTwoTurn.rivalPass => OneTwoRivalPicking(
                  offer: round.offer,
                  ballName: round.ball.name,
                  rivalName: rivalName,
                ),
                OneTwoTurn.myReceive => OneTwoReceiveCard(
                  question: question,
                  rivalName: rivalName,
                  isRandom: round.isPassRandom,
                ),
                OneTwoTurn.rivalReceive => OneTwoRivalAnsweringCard(
                  question: question,
                  rivalName: rivalName,
                  isRandom: round.isPassRandom,
                ),
                OneTwoTurn.done => const SizedBox.shrink(),
              },
            ],
          ),
        ),
        answerBar: turn == OneTwoTurn.myReceive
            ? AnswerBar(
                prompt: question,
                placeholder: l10n.oneTwoBarPlaceholder,
                sendLabel: l10n.oneTwoBarSend,
                accent: NightMatchColors.accent,
                deadline: deadline,
                totalTime: answerMs is num
                    ? Duration(milliseconds: answerMs.toInt())
                    : null,
                onSubmitted: onAnswer,
              )
            : null,
      );
    },
  );
}
