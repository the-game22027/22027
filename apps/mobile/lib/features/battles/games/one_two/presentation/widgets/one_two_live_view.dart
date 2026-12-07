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
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_rally_strip.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_turn.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_turn_card.dart';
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

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, serverNow) {
      final l10n = AppLocalizations.of(context);
      final youId = battle.youParticipantId;
      final rivalName = findRivalPlayer(battle)?.displayName ?? '';
      final turn = findOneTwoTurn(round, youId);
      final deadline = round.deadline;
      final target = battle.publicConfig['targetScore'];
      final answerMs = battle.publicConfig['answerMs'];
      final pickMs = battle.publicConfig['pickMs'];
      final passNo = round.chain.length + 1;
      final question = describePassQuestion(
        round.passType ?? '',
        round.ball.name,
        l10n,
        passNo: passNo,
      );
      final secondsLeft = deadline == null
          ? 0
          : countSecondsLeft(deadline, serverNow);
      final totalMs = switch (turn) {
        OneTwoTurn.myPass || OneTwoTurn.rivalPass => pickMs,
        _ => answerMs,
      };
      final shareLeft = deadline != null && totalMs is num && totalMs > 0
          ? deadline.difference(serverNow).inMilliseconds / totalMs
          : null;
      Widget turnCard(String label, Color color, Widget child) =>
          OneTwoTurnCard(
            label: label,
            color: color,
            secondsLeft: secondsLeft,
            shareLeft: shareLeft,
            child: child,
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
              OneTwoRallyStrip(round: round, youId: youId),
              const SizedBox(height: MatchSpacing.medium),
              OneTwoBallCard(
                round: round,
                youId: youId,
                isBallMine:
                    turn == OneTwoTurn.myPass || turn == OneTwoTurn.myReceive,
              ),
              const SizedBox(height: MatchSpacing.medium),
              switch (turn) {
                OneTwoTurn.myPass => turnCard(
                  l10n.oneTwoPickTitle(rivalName),
                  NightMatchColors.accent,
                  OneTwoOfferList(
                    offer: round.offer,
                    ballName: round.ball.name,
                    passNo: passNo,
                    onPass: onPass,
                  ),
                ),
                OneTwoTurn.rivalPass => turnCard(
                  l10n.oneTwoRivalPicking(rivalName),
                  NightMatchColors.rival,
                  OneTwoOfferList(
                    offer: round.offer,
                    ballName: round.ball.name,
                    passNo: passNo,
                  ),
                ),
                OneTwoTurn.myReceive => turnCard(
                  round.isPassRandom
                      ? l10n.oneTwoPassedToYouRandom(rivalName)
                      : l10n.oneTwoPassedToYou(rivalName),
                  NightMatchColors.accent,
                  OneTwoPassQuestion(
                    question: question,
                    isRivalAnswering: false,
                  ),
                ),
                OneTwoTurn.rivalReceive => turnCard(
                  l10n.oneTwoChipRivalReceive(rivalName),
                  NightMatchColors.rival,
                  OneTwoPassQuestion(
                    question: question,
                    isRivalAnswering: true,
                  ),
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
