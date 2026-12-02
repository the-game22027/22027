import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/hex/domain/events/hex_events.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_race_outcome.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/actions/hex_actions.dart';
import 'package:the_game/features/battles/games/hex/presentation/views/hex_finished_view.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_live_view.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_race_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live screen of `HEX` (الهجمة, `08` §13): the board (`HexPlay`) and its result (`HexResult`).
/// It sends picks, clears and answers, and shows what the server sent back.
class HexScreen extends ConsumerStatefulWidget {
  const HexScreen({required this.battle, this.onReportQuestion, super.key});

  final BattleState battle;
  final ValueChanged<String>? onReportQuestion;

  @override
  ConsumerState<HexScreen> createState() => _HexScreenState();
}

class _HexScreenState extends ConsumerState<HexScreen> {
  StreamSubscription<BattleServerEvent>? _subscription;

  /// The board as last seen: `round:result` clears the round, but the result needs its letters.
  HexRound? _lastBoard;
  bool _isClearMode = false;
  bool _isPickSending = false;
  String _lastTyped = '';

  /// About your own answer in the race of pick number [_noticePick].
  HexNotice? _notice;
  int _noticePick = -1;

  @override
  void initState() {
    super.initState();
    _rememberBoard();
    _subscription = ref
        .read(battleSocketConnectionProvider)
        .events
        .listen(_onServerEvent);
  }

  @override
  void didUpdateWidget(covariant HexScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rememberBoard();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _rememberBoard() {
    final round = widget.battle.currentRound;
    if (round is! HexRound) return;
    _lastBoard = round;
    final isMyPick =
        round.phase == HexPhase.picking &&
        round.turnParticipantId == widget.battle.youParticipantId;
    if (!isMyPick) _isClearMode = false;
  }

  /// Your lockout and the board's last claim, which can arrive in the same frame as the result.
  void _onServerEvent(BattleServerEvent event) {
    if (!mounted) return;
    final board = _lastBoard;
    if (event is HexWrongAnswer &&
        event.participantId == widget.battle.youParticipantId) {
      final seconds = countSecondsLeft(event.lockedUntil, event.serverTime);
      final l10n = AppLocalizations.of(context);
      _showNotice(
        HexNotice(
          l10n.hexNoticeWrong(_lastTyped, seconds),
          HexNoticeTone.wrong,
          badge: l10n.hexBadgeSeconds(seconds),
        ),
      );
    } else if (event is HexCellClaimed && board != null) {
      final owners = [...board.owners]..[event.cell] = event.participantId;
      setState(() {
        _lastBoard = board.copyWith(
          owners: owners,
          lastRace: HexRaceOutcome(
            cell: event.cell,
            question: board.question ?? '',
            winnerId: event.participantId,
            player: event.player,
          ),
        );
      });
    }
  }

  void _showNotice(HexNotice notice) => setState(() {
    _notice = notice;
    _noticePick = _lastBoard?.picks ?? -1;
  });

  Future<void> _pick(int cell) async {
    if (_isPickSending) return;
    final clear = _isClearMode;
    setState(() {
      _isPickSending = true;
      _isClearMode = false;
    });
    try {
      await ref
          .read(battleSessionProvider.notifier)
          .hex
          .pickCell(cell, clear: clear);
    } finally {
      if (mounted) setState(() => _isPickSending = false);
    }
  }

  Future<void> _answer(HexRound round, String text) async {
    _lastTyped = text;
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(battleSessionProvider.notifier)
        .hex
        .answer(text);
    if (!mounted) return;
    if (result case BattleCommandRejected(code: 'WRONG_LETTER')) {
      _showNotice(
        HexNotice(
          l10n.hexNoticeWrongLetter(text, round.letter ?? ''),
          HexNoticeTone.letter,
          badge: l10n.hexBadgeWrongLetter,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.battle.currentRound;
    if (round is HexRound && round.phase != HexPhase.closed) {
      return HexLiveView(
        battle: widget.battle,
        round: round,
        isClearMode: _isClearMode,
        onToggleClear: () => setState(() => _isClearMode = !_isClearMode),
        onCellTap: _isPickSending ? null : (cell) => unawaited(_pick(cell)),
        onAnswer: (text) => unawaited(_answer(round, text)),
        notice: _noticePick == round.picks ? _notice : null,
      );
    }
    return HexFinishedView(
      battle: widget.battle,
      lastBoard: _lastBoard,
      onReportQuestion: widget.onReportQuestion,
    );
  }
}
