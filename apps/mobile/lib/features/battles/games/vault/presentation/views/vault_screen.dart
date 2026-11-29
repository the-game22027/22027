import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';
import 'package:the_game/features/battles/games/vault/presentation/actions/vault_actions.dart';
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
  int? _roundNo;
  List<String> _slots = const [];
  int _activeSlot = 0;
  List<String> _lastQuestions = const [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _syncRound(widget.battle.currentRound, useInitial: true);
    if (widget.initialQuestions case final qs?) _lastQuestions = qs;
  }

  @override
  void didUpdateWidget(VaultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRound(widget.battle.currentRound);
  }

  void _syncRound(Object? rawRound, {bool useInitial = false}) {
    if (rawRound is! VaultRound) return;
    _lastQuestions = rawRound.questions;
    final leaked = {
      for (final l in rawRound.leakedAnswers) l.position: l.answer,
    };
    if (_roundNo != rawRound.roundNo || _slots.length != rawRound.slotCount) {
      _roundNo = rawRound.roundNo;
      final seed = useInitial ? widget.initialValues : null;
      _slots = List<String>.generate(rawRound.slotCount, (i) {
        if (leaked.containsKey(i)) return '${leaked[i]}';
        return seed != null && i < seed.length ? seed[i] : '';
      });
      _activeSlot = _firstEditableSlot(leaked.keys.toSet());
      return;
    }
    for (final e in leaked.entries) {
      if (e.key < _slots.length) _slots[e.key] = '${e.value}';
    }
    if (leaked.containsKey(_activeSlot)) {
      _activeSlot = _firstEditableSlot(leaked.keys.toSet());
    }
  }

  int _firstEditableSlot(Set<int> leaked) {
    for (var i = 0; i < _slots.length; i++) {
      if (!leaked.contains(i) && _slots[i].isEmpty) return i;
    }
    for (var i = 0; i < _slots.length; i++) {
      if (!leaked.contains(i)) return i;
    }
    return 0;
  }

  void _pressDigit(String digit, Set<int> leaked) {
    if (_slots.isEmpty || leaked.contains(_activeSlot)) return;
    if (_slots[_activeSlot].length >= 4) return;
    setState(() => _slots[_activeSlot] = '${_slots[_activeSlot]}$digit');
  }

  void _backspace(Set<int> leaked) {
    if (_slots.isEmpty) return;
    setState(() {
      for (var i = _activeSlot; i >= 0; i--) {
        if (!leaked.contains(i) && _slots[i].isNotEmpty) {
          _activeSlot = i;
          _slots[i] = _slots[i].substring(0, _slots[i].length - 1);
          return;
        }
      }
    });
  }

  void _nextSlot(Set<int> leaked) {
    if (_slots.isEmpty) return;
    for (var offset = 1; offset <= _slots.length; offset++) {
      final candidate = (_activeSlot + offset) % _slots.length;
      if (!leaked.contains(candidate)) {
        setState(() => _activeSlot = candidate);
        return;
      }
    }
  }

  Future<void> _submit(Set<int> leaked) async {
    final answers = [for (final s in _slots) int.tryParse(s)];
    if (answers.any((n) => n == null)) return;
    setState(() => _isSubmitting = true);
    try {
      final result = await ref
          .read(battleSessionProvider.notifier)
          .vault
          .tryAnswers(answers.cast<int>());
      if (!mounted) return;
      if (result case BattleCommandAccepted(
        :final ack,
      ) when ack['data'] is Map) {
        setState(() {
          for (var i = 0; i < _slots.length; i++) {
            if (!leaked.contains(i)) _slots[i] = '';
          }
          _activeSlot = _firstEditableSlot(leaked);
        });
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
      slots: _slots,
      activeSlot: _activeSlot,
      isSubmitting: _isSubmitting,
      onSelectSlot: (i) => setState(() => _activeSlot = i),
      onDigit: (d) => _pressDigit(d, leakedSet),
      onBackspace: () => _backspace(leakedSet),
      onNextSlot: () => _nextSlot(leakedSet),
      onSubmit: () => _submit(leakedSet),
    );
  }
}
