import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/one_two/domain/events/one_two_events.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_reveal.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';
import 'package:the_game/features/battles/games/one_two/presentation/actions/one_two_actions.dart';
import 'package:the_game/features/battles/games/one_two/presentation/views/one_two_finished_view.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_live_view.dart';

/// Live screen of `ONE_TWO` (وان تو, `08` §15): the rally (`OneTwoPlay`) and the result after
/// each rally (`OneTwoResult`). It sends the pass and the answer, and shows what the server
/// sent back.
class OneTwoScreen extends ConsumerStatefulWidget {
  const OneTwoScreen({required this.battle, this.onReportQuestion, super.key});

  final BattleState battle;
  final ValueChanged<String>? onReportQuestion;

  @override
  ConsumerState<OneTwoScreen> createState() => _OneTwoScreenState();
}

class _OneTwoScreenState extends ConsumerState<OneTwoScreen> {
  /// What each missed text matched: the reveal does not repeat it, and `round:result` clears
  /// the round, often in the same frame as `oneTwo:missed`. So it is read from the event itself.
  final Map<int, EntityRef> _missedEntityByRound = {};
  StreamSubscription<BattleServerEvent>? _subscription;
  bool _isPassSending = false;

  @override
  void initState() {
    super.initState();
    // After a resync the round may already hold the miss.
    final round = widget.battle.currentRound;
    if (round is OneTwoRound && round.missedEntity != null) {
      _missedEntityByRound[round.roundNo] = round.missedEntity!;
    }
    _subscription = ref
        .read(battleSocketConnectionProvider)
        .events
        .listen(_rememberMissedEntity);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _rememberMissedEntity(BattleServerEvent event) {
    if (!mounted || event is! OneTwoMissed) return;
    final entity = event.entity;
    if (entity == null) return;
    setState(() => _missedEntityByRound[event.roundNo] = entity);
  }

  Future<void> _pass(String passType) async {
    if (_isPassSending) return;
    setState(() => _isPassSending = true);
    try {
      await ref.read(battleSessionProvider.notifier).oneTwo.pass(passType);
    } finally {
      if (mounted) setState(() => _isPassSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.battle.currentRound;
    final reveals = [
      for (final ended in widget.battle.finishedRounds)
        ?tryReadOneTwoReveal(ended),
    ];
    // After a miss the round stays on screen until the server's reveal of it arrives.
    if (round is OneTwoRound &&
        (round.phase != OneTwoPhase.closed ||
            !reveals.any((reveal) => reveal.roundNo == round.roundNo))) {
      return OneTwoLiveView(
        battle: widget.battle,
        round: round,
        onPass: _isPassSending ? null : (type) => unawaited(_pass(type)),
        onAnswer: (text) => unawaited(
          ref.read(battleSessionProvider.notifier).oneTwo.answer(text),
        ),
      );
    }
    return OneTwoFinishedView(
      battle: widget.battle,
      reveals: reveals,
      missedEntityByRound: _missedEntityByRound,
      onReportQuestion: widget.onReportQuestion,
    );
  }
}
