import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/presentation/actions/imposter_actions.dart';
import 'package:the_game/features/battles/games/imposter/presentation/views/imposter_finished_view.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_clue_cards.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_live_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live screen of `IMPOSTER` (الإمبوستر, `08` §18): the round (`ImposterPlay`) and its result
/// (`ImposterResult`). It sends clues, votes and the last guess, and shows what the server sent
/// back; the role card and the feed line are the only things it keeps itself.
class ImposterScreen extends ConsumerStatefulWidget {
  const ImposterScreen({
    required this.battle,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final ValueChanged<String>? onReportQuestion;

  @override
  ConsumerState<ImposterScreen> createState() => _ImposterScreenState();
}

class _ImposterScreenState extends ConsumerState<ImposterScreen> {
  /// The round whose role card you dismissed.
  int? _roleSeenRound;

  /// What happened to your last clue, for the turn named by [_feedTurn].
  (String, ImposterFeedTone)? _feed;
  String? _feedTurn;
  bool _isVoteSending = false;

  ImposterActions get _actions =>
      ref.read(battleSessionProvider.notifier).imposter;

  String? _turnKeyOf(ImposterRound round) {
    final turn = round.turn;
    return turn == null
        ? null
        : '${round.roundNo}-${turn.clueRound}-${turn.participantId}';
  }

  Future<void> _giveClue(ImposterRound round, String text) async {
    final l10n = AppLocalizations.of(context);
    final turnKey = _turnKeyOf(round);
    final result = await _actions.giveClue(text);
    if (!mounted) return;
    final feed = switch (result) {
      BattleCommandRejected(code: 'CLUE_NAMES_A_PLAYER') => (
        l10n.imposterFeedRefused,
        ImposterFeedTone.wrong,
      ),
      BattleCommandRejected(code: 'CLUE_TOO_LONG') => (
        l10n.imposterFeedTooLong(round.maxClueLength),
        ImposterFeedTone.wrong,
      ),
      BattleCommandAccepted() => (
        l10n.imposterFeedSaid(text),
        ImposterFeedTone.mine,
      ),
      _ => null,
    };
    if (feed != null) {
      setState(() {
        _feed = feed;
        _feedTurn = turnKey;
      });
    }
  }

  Future<void> _vote(String participantId) async {
    if (_isVoteSending) return;
    setState(() => _isVoteSending = true);
    try {
      await _actions.voteFor(participantId);
    } finally {
      if (mounted) setState(() => _isVoteSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomCode = ref.watch(
      battleSessionProvider.select((session) => session.room?.code),
    );
    final round = widget.battle.currentRound;
    if (round is! ImposterRound) {
      return ImposterFinishedView(
        battle: widget.battle,
        roomCode: roomCode,
        onReportQuestion: widget.onReportQuestion,
      );
    }
    return ImposterLiveView(
      battle: widget.battle,
      round: round,
      roomCode: roomCode,
      isRoleShown: _roleSeenRound != round.roundNo,
      onRoleSeen: () => setState(() => _roleSeenRound = round.roundNo),
      onClue: (text) => unawaited(_giveClue(round, text)),
      onVote: _isVoteSending ? null : (id) => unawaited(_vote(id)),
      onGuess: (text) => unawaited(_actions.guessSecret(text)),
      feed: _feedTurn == _turnKeyOf(round) ? _feed : null,
    );
  }
}
