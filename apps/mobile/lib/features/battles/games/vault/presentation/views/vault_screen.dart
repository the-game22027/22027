import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';
import 'package:the_game/features/battles/games/vault/presentation/actions/vault_actions.dart';
import 'package:the_game/features/battles/games/vault/presentation/view_models/vault_code_entry.dart';
import 'package:the_game/features/battles/games/vault/presentation/view_models/vault_feedback.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_active_play_view.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_result_view.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_world.dart';

/// Live الخزنة screen (`VaultPlay`, `VaultLeak`, `VaultLocked`, `VaultOpened`).
class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({
    required this.battle,
    this.initialValues,
    this.initialQuestions,
    super.key,
  });

  final BattleState battle;

  /// Optional pre-filled slot strings for golden tests (`VaultPlay.dc.html`).
  final List<String>? initialValues;

  /// Optional questions shown on a finished round when opened directly in tests.
  final List<String>? initialQuestions;

  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  final _entry = VaultCodeEntry();
  List<String> _lastQuestions = const [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.battle.currentRound case final VaultRound round) {
      _entry.followRound(round, seed: widget.initialValues);
      _lastQuestions = round.questions;
    }
    if (widget.initialQuestions case final qs?) _lastQuestions = qs;
  }

  @override
  void didUpdateWidget(VaultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.battle.currentRound case final VaultRound after) {
      final before = oldWidget.battle.currentRound;
      _playFeedback(
        findVaultFeedback(
          before: before is VaultRound ? before : null,
          after: after,
          me: widget.battle.youParticipantId,
        ),
      );
      _entry.followRound(after);
      _lastQuestions = after.questions;
    }
  }

  /// The haptics of the server's events (games UX pass §12.1); the rival's try is only seen.
  void _playFeedback(List<VaultFeedback> moments) {
    for (final moment in moments) {
      switch (moment) {
        case VaultFeedback.leak:
          playTickHaptic();
        case VaultFeedback.myWrongCode:
          playNoHaptic();
        case VaultFeedback.rivalWrongTry:
          break;
      }
    }
  }

  Future<void> _submit(Set<int> leaked) async {
    final code = _entry.readCode();
    if (code == null) return;
    setState(() => _isSubmitting = true);
    try {
      final result = await ref
          .read(battleSessionProvider.notifier)
          .vault
          .tryAnswers(code);
      if (!mounted) return;
      if (result case BattleCommandAccepted(
        :final ack,
      ) when ack['data'] is Map) {
        setState(() => _entry.clearTypedSlots(leaked));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.battle.currentRound;
    final lastFinished = widget.battle.finishedRounds.lastOrNull;

    if (round is! VaultRound) {
      if (lastFinished != null) {
        final openedByMe =
            lastFinished.reveal['openedBy'] == widget.battle.youParticipantId;
        return BattleScaffold(
          world: VaultWorld(mode: openedByMe ? VaultMode.open : VaultMode.play),
          bar: BattleBarOfState(battle: widget.battle),
          body: VaultResultView(
            battle: widget.battle,
            result: lastFinished,
            questions: _lastQuestions,
          ),
        );
      }
      return BattleScaffold(
        world: const VaultWorld(),
        bar: BattleBarOfState(battle: widget.battle),
        body: const Padding(
          padding: EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
          child: LoadingCards(count: 2),
        ),
      );
    }

    final leakedSet = {for (final leak in round.leakedAnswers) leak.position};
    return VaultActivePlayView(
      battle: widget.battle,
      round: round,
      slots: _entry.slots,
      activeSlot: _entry.activeSlot,
      isSubmitting: _isSubmitting,
      onSelectSlot: (i) => setState(() => _entry.activeSlot = i),
      onDigit: (d) => setState(() => _entry.typeDigit(d, leakedSet)),
      onBackspace: () => setState(() => _entry.deleteLastDigit(leakedSet)),
      onNextSlot: () => setState(() => _entry.moveToNextSlot(leakedSet)),
      onSubmit: () => _submit(leakedSet),
    );
  }
}
