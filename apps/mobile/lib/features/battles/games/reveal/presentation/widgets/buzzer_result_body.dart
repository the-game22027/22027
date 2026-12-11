import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/route_memory.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/buzzer_reveal.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_answer_card.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_next_round_in.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_points_line.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_round_headline.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_round_memory.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The round is over (artboards `BuzzerResult`, `BuzzerRoundLost`): who got it, the answer,
/// what each player said with the server's verdict and points, and when the next round starts.
/// Its celebration and the `yes` haptic play once per result, even if the screen is rebuilt.
class BuzzerResultBody extends StatefulWidget {
  const BuzzerResultBody({
    required this.battle,
    required this.moment,
    super.key,
  });

  final BattleState battle;
  final BuzzerRoundOver moment;

  @override
  State<BuzzerResultBody> createState() => _BuzzerResultBodyState();
}

class _BuzzerResultBodyState extends State<BuzzerResultBody> {
  String? _shownMomentKey;
  bool _isFirstShow = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _claimResultIfNew();
  }

  @override
  void didUpdateWidget(BuzzerResultBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    _claimResultIfNew();
  }

  void _claimResultIfNew() {
    final result = widget.moment.result;
    final momentKey =
        'buzzer-result:${widget.battle.battleId}:${result.roundNo}:${result.questionId}';
    if (momentKey == _shownMomentKey) return;
    _shownMomentKey = momentKey;
    _isFirstShow = claimFirstShowOfMoment(context, momentKey);
    if (_isFirstShow && widget.moment.didIWin) playYesHaptic();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battle = widget.battle;
    final result = widget.moment.result;
    final reveal = readBuzzerReveal(result.reveal);
    final me = battle.youParticipantId;
    final nextRoundAt = findNextRoundAt(battle);
    BuzzerPointsLine lineOf(String participantId, {required bool isMe}) =>
        BuzzerPointsLine(
          name: isMe
              ? l10n.battleYou
              : battle.findPlayer(participantId)?.displayName ?? '',
          points: result.pointsByParticipant[participantId] ?? 0,
          playerColor: isMe ? NightMatchColors.accent : NightMatchColors.rival,
          describeAnswer: isMe
              ? l10n.battleBuzzerYouSaid
              : l10n.battleBuzzerPlayerSaid,
          answer: reveal.playerAnswers[participantId],
          isRight: result.winnerParticipantIds.contains(participantId),
          isAnimated: _isFirstShow,
        );
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 34),
      children: [
        BuzzerRoundHeadline(
          battle: battle,
          moment: widget.moment,
          isAnimated: _isFirstShow,
        ),
        const SizedBox(height: MatchSpacing.extraLarge),
        BuzzerAnswerCard(
          reveal: reveal,
          answerKind: recallAnswerKindOfRound(
            context,
            battle.battleId,
            result.roundNo,
          ),
          isMyWin: widget.moment.didIWin,
          isAnimated: _isFirstShow,
        ),
        const SizedBox(height: MatchSpacing.large),
        lineOf(me, isMe: true),
        for (final player in battle.players)
          if (player.participantId != me) ...[
            const SizedBox(height: MatchSpacing.small),
            lineOf(player.participantId, isMe: false),
          ],
        if (nextRoundAt != null) ...[
          const SizedBox(height: MatchSpacing.extraLarge),
          BuzzerNextRoundIn(startsAt: nextRoundAt),
        ],
      ],
    );
  }
}
