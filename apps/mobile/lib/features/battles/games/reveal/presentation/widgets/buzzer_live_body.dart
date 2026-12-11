import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_feedback.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_live_notices.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_notice_slot.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_card.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_stage.dart';

/// The middle of the buzzer screen while a round is live: the question, then what is happening
/// (the buzzer, my buzz, the rival's buzz, a wrong answer). Its three parts keep their places,
/// so each one animates its own changes.
class BuzzerLiveBody extends StatelessWidget {
  const BuzzerLiveBody({
    required this.battle,
    required this.moment,
    required this.round,
    required this.pressStatus,
    required this.onBuzz,
    super.key,
  });

  final BattleState battle;
  final BuzzerMoment moment;
  final RevealRound round;
  final BuzzPressStatus pressStatus;
  final VoidCallback? onBuzz;

  @override
  Widget build(BuildContext context) {
    final intervalMs = battle.publicConfig['revealIntervalMs'];
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 24),
      children: [
        BuzzerQuestionCard(
          round: round,
          flow: findRevealFlowOf(moment),
          isHighlighted: moment is BuzzerAnswering,
          revealIntervalMs: intervalMs is num ? intervalMs.toInt() : null,
        ),
        BuzzerNoticeSlot(notice: buildBuzzerNotice(context, battle, moment)),
        const SizedBox(height: MatchSpacing.huge),
        BuzzerStage(
          battle: battle,
          moment: moment,
          pressStatus: pressStatus,
          onBuzz: onBuzz,
        ),
      ],
    );
  }
}
