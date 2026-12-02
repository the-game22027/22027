import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/features/battles/games/auction/presentation/actions/auction_actions.dart';
import 'package:the_game/features/battles/games/auction/presentation/views/auction_finished_view.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_live_view.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_settings.dart';

/// Live screen of `AUCTION` (المزاد, `08` §11): the round (`AuctionPlay`) and its result
/// (`AuctionResult`). It sends the pick, the bids, the call and the answers, and shows what the
/// server sent back.
class AuctionScreen extends ConsumerStatefulWidget {
  const AuctionScreen({required this.battle, this.onReportQuestion, super.key});

  final BattleState battle;
  final ValueChanged<String>? onReportQuestion;

  @override
  ConsumerState<AuctionScreen> createState() => _AuctionScreenState();
}

class _AuctionScreenState extends ConsumerState<AuctionScreen> {
  /// The round as last seen: `round:result` clears it, but the result needs the list titles.
  AuctionRound? _lastRound;
  int? _draftBid;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _rememberRound();
  }

  @override
  void didUpdateWidget(covariant AuctionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rememberRound();
  }

  void _rememberRound() {
    final round = widget.battle.currentRound;
    if (round is AuctionRound) _lastRound = round;
  }

  /// Runs one command and keeps the buttons off until the server answers.
  Future<void> _send(Future<Object?> Function() command) async {
    if (_isSending) return;
    setState(() => _isSending = true);
    try {
      await command();
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  AuctionActions get _actions =>
      ref.read(battleSessionProvider.notifier).auction;

  /// The number on the stepper: never below the lowest legal bid, never above the list.
  int _draftFor(AuctionRound round, AuctionSettings settings) {
    final listSize = round.lists[round.pickedList ?? 0].answerCount;
    final floor = (round.currentBid ?? settings.minOpeningBid - 1) + 1;
    return (_draftBid ?? floor).clamp(
      floor,
      listSize < floor ? floor : listSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.battle.currentRound;
    if (round is AuctionRound && round.phase != AuctionPhase.closed) {
      final settings = AuctionSettings(widget.battle.publicConfig);
      return AuctionLiveView(
        battle: widget.battle,
        round: round,
        draftBid: _draftFor(round, settings),
        onDraftBid: (amount) => setState(() => _draftBid = amount),
        onPick: _isSending
            ? null
            : (list) => unawaited(_send(() => _actions.pickList(list))),
        onBid: _isSending
            ? null
            : (amount) => unawaited(
                _send(() async {
                  final result = await _actions.bid(amount);
                  _draftBid = null;
                  return result;
                }),
              ),
        onCall: _isSending ? null : () => unawaited(_send(_actions.callBid)),
        onAnswer: (text) => unawaited(_actions.answer(text)),
      );
    }
    return AuctionFinishedView(
      battle: widget.battle,
      lastRound: _lastRound,
      onReportQuestion: widget.onReportQuestion,
    );
  }
}
