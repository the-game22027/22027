import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/shake_on_signal.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_answer_bar.dart';

/// The bottom of the buzzer screen. The answer bar slides up when the server gives me the buzz;
/// after `round:wrong` names me it stays a moment, switched off, shakes, then slides away
/// (`games-ux-pass.md` §2.3). Empty the rest of the time.
class BuzzerAnswerBarSlot extends StatefulWidget {
  const BuzzerAnswerBarSlot({
    required this.battle,
    required this.moment,
    super.key,
  });

  final BattleState battle;
  final BuzzerMoment moment;

  @override
  State<BuzzerAnswerBarSlot> createState() => _BuzzerAnswerBarSlotState();
}

class _BuzzerAnswerBarSlotState extends State<BuzzerAnswerBarSlot> {
  /// How long the switched-off bar stays after my wrong answer: the shake, then a beat.
  static const _stayAfterWrongAnswer = Duration(milliseconds: 450);

  /// The round of the bar on screen: the one I am answering, or just got wrong.
  RevealRound? _barRound;
  WrongAnswerGiven? _wrongAnswerShaking;
  Timer? _leaveTimer;

  @override
  void initState() {
    super.initState();
    if (widget.moment case BuzzerAnswering(:final round)) _barRound = round;
  }

  @override
  void didUpdateWidget(BuzzerAnswerBarSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final moment = widget.moment;
    final wasAnswering = oldWidget.moment is BuzzerAnswering;
    if (moment is BuzzerAnswering) {
      _stopShaking();
      _barRound = moment.round;
    } else if (wasAnswering &&
        moment is BuzzerLockedOut &&
        moment.myWrongAnswer != null &&
        !isReducedMotionOn(context)) {
      _wrongAnswerShaking = moment.myWrongAnswer;
      _leaveTimer = Timer(_stayAfterWrongAnswer, () {
        if (mounted) setState(_hideBar);
      });
    } else if (_wrongAnswerShaking == null) {
      _barRound = null;
    }
  }

  void _stopShaking() {
    _leaveTimer?.cancel();
    _wrongAnswerShaking = null;
  }

  void _hideBar() {
    _stopShaking();
    _barRound = null;
  }

  @override
  void dispose() {
    _leaveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final round = _barRound;
    final wrongAnswer = _wrongAnswerShaking;
    return AnimatedSize(
      duration: findMotionDuration(context, const Duration(milliseconds: 220)),
      curve: Curves.easeOutCubic,
      // The bar's top leads, so it slides up from the bottom edge.
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      child: round == null
          ? const SizedBox(width: double.infinity)
          : ShakeOnSignal(
              signal: wrongAnswer?.seq ?? wrongAnswer,
              child: BuzzerAnswerBar(
                round: round,
                battle: widget.battle,
                isEnabled: wrongAnswer == null,
              ),
            ),
    );
  }
}
