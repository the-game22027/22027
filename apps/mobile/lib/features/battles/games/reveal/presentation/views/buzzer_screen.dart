import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/worlds/studio_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/actions/reveal_actions.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_feedback.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_answer_bar_slot.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_live_body.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_result_body.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_round_memory.dart';

/// البازر (artboards on the buzzer page): clues appear one by one, the first to buzz answers.
/// Every state comes from the server's events; the app only sends the buzz and the answer, and
/// keeps one thing of its own: my press waiting for the server's word.
class BuzzerScreen extends ConsumerStatefulWidget {
  const BuzzerScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  ConsumerState<BuzzerScreen> createState() => _BuzzerScreenState();
}

class _BuzzerScreenState extends ConsumerState<BuzzerScreen> {
  int? _pressRoundNo;
  BuzzPressStatus _pressStatus = BuzzPressStatus.idle;

  BuzzPressStatus _findPressStatusIn(RevealRound? round) =>
      round != null && round.roundNo == _pressRoundNo
      ? _pressStatus
      : BuzzPressStatus.idle;

  void _changePressStatus(RevealRound? round, BuzzPressStatus status) {
    _pressRoundNo = round?.roundNo;
    _pressStatus = status;
  }

  @override
  void didUpdateWidget(BuzzerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = findBuzzerMoment(oldWidget.battle);
    final after = findBuzzerMoment(widget.battle);
    final round = findLiveRound(after);
    final feedback = findBuzzerFeedback(
      before: before,
      after: after,
      pressStatus: _findPressStatusIn(round),
    );
    switch (feedback) {
      case BuzzerFeedback.myBuzz:
        playSlamHaptic();
        _changePressStatus(round, BuzzPressStatus.idle);
      case BuzzerFeedback.rivalBuzz:
        playThudHaptic();
      case BuzzerFeedback.lostTheRace:
        playNoHaptic();
        _changePressStatus(round, BuzzPressStatus.lostTheRace);
      case BuzzerFeedback.myWrong:
        playNoHaptic();
      case null:
        break;
    }
    // The rival answered wrong: the buzzer is free for me again.
    if (before is BuzzerRivalAnswering && after is BuzzerRevealing) {
      _changePressStatus(round, BuzzPressStatus.idle);
    }
  }

  Future<void> _buzz(RevealRound round) async {
    if (_findPressStatusIn(round) != BuzzPressStatus.idle) return;
    setState(() => _changePressStatus(round, BuzzPressStatus.waitingForServer));
    final result = await ref.read(battleSessionProvider.notifier).reveal.buzz();
    final isStillWaiting =
        mounted &&
        _findPressStatusIn(round) == BuzzPressStatus.waitingForServer;
    // Accepted: keep waiting, `round:buzzed` names the holder.
    if (!isStillWaiting || result is! BattleCommandRejected) return;
    final hasLostTheRace = result.code == 'BUZZ_TAKEN';
    if (hasLostTheRace) playNoHaptic();
    setState(
      () => _changePressStatus(
        round,
        hasLostTheRace ? BuzzPressStatus.lostTheRace : BuzzPressStatus.idle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final battle = widget.battle;
    final moment = findBuzzerMoment(battle);
    final round = findLiveRound(moment);
    if (round != null) {
      rememberAnswerKindOfRound(context, battle.battleId, round);
    }
    return BattleScaffold(
      world: StudioWorld(
        mode: switch (moment) {
          BuzzerAnswering() => StudioMode.buzz,
          BuzzerLockedOut() ||
          BuzzerRevealing(rivalWrongAnswer: _?) => StudioMode.wrong,
          BuzzerRoundOver(didIWin: true) => StudioMode.win,
          _ => StudioMode.play,
        },
        presence: moment is BuzzerAnswering
            ? WorldPresence.faint
            : WorldPresence.full,
      ),
      bar: BattleBarOfState(battle: battle),
      body: switch (moment) {
        BuzzerRoundOver() => BuzzerResultBody(battle: battle, moment: moment),
        _ when round != null => BuzzerLiveBody(
          battle: battle,
          moment: moment,
          round: round,
          pressStatus: _findPressStatusIn(round),
          onBuzz: () => _buzz(round),
        ),
        _ => const SizedBox.shrink(),
      },
      answerBar: BuzzerAnswerBarSlot(battle: battle, moment: moment),
    );
  }
}
