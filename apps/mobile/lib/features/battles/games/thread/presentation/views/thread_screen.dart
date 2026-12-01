import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/thread/domain/events/thread_events.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';
import 'package:the_game/features/battles/games/thread/presentation/actions/thread_actions.dart';
import 'package:the_game/features/battles/games/thread/presentation/views/thread_finished_view.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_feed.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_live_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live screen of `THREAD` (الخيط, `08` §17): the race (`ThreadPlay`), the reveal after each
/// thread and the segment's result (`ThreadResult`). It sends answers and the jump, and shows
/// what the server sent back.
class ThreadScreen extends ConsumerStatefulWidget {
  const ThreadScreen({required this.battle, this.onReportQuestion, super.key});

  final BattleState battle;
  final ValueChanged<String>? onReportQuestion;

  @override
  ConsumerState<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends ConsumerState<ThreadScreen> {
  StreamSubscription<BattleServerEvent>? _subscription;
  final Map<int, ThreadRoundMemory> _memories = {};
  ThreadFeed? _feed;
  int? _feedRoundNo;
  bool _isJumpSending = false;

  @override
  void initState() {
    super.initState();
    _subscription = ref
        .read(battleSocketConnectionProvider)
        .events
        .listen(_onServerEvent);
  }

  @override
  void didUpdateWidget(covariant ThreadScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final round = widget.battle.currentRound;
    if (round is ThreadRound && round.yourJumpedFromRoom != null) {
      _memoryOf(round.roundNo).jumpedFromRoom = round.yourJumpedFromRoom;
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  ThreadRoundMemory _memoryOf(int roundNo) =>
      _memories.putIfAbsent(roundNo, ThreadRoundMemory.new);

  void _showFeed(int roundNo, ThreadFeed feed) => setState(() {
    _feed = feed;
    _feedRoundNo = roundNo;
  });

  /// "كريم سبقك": the rival moved past your room (the room number is all the server sends).
  void _onServerEvent(BattleServerEvent event) {
    final round = widget.battle.currentRound;
    if (!mounted || event is! ThreadProgressed || round is! ThreadRound) return;
    final youId = widget.battle.youParticipantId;
    final myRoom = round.roomsByParticipant[youId] ?? 0;
    if (event.participantId == youId ||
        event.room <= myRoom ||
        event.room >= round.roomCount) {
      return;
    }
    final rivalName = findRivalPlayer(widget.battle)?.displayName ?? '';
    final l10n = AppLocalizations.of(context);
    _showFeed(
      event.roundNo,
      ThreadFeed(
        l10n.threadFeedRivalAhead(rivalName, event.room + 1),
        ThreadFeedTone.rival,
      ),
    );
  }

  Future<void> _answer(ThreadRound round, String text) async {
    final room = round.yourRoom;
    if (room == null) return;
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(battleSessionProvider.notifier)
        .thread
        .answer(room.room, text);
    if (!mounted) return;
    final memory = _memoryOf(round.roundNo);
    final verdict = switch (result) {
      BattleCommandAccepted(:final ack) =>
        (ack['data'] as Map<String, Object?>?)?['result'],
      BattleCommandRejected(code: 'LOCKED_OUT') => 'LOCKED_OUT',
      _ => null,
    };
    switch (verdict) {
      case 'RIGHT':
        final answered = room.isJumping ? room.room + 1 : room.room;
        memory.typedByRoom[answered] = text;
        _showFeed(
          round.roundNo,
          answered + 1 >= round.roomCount
              ? ThreadFeed(l10n.threadFeedFinished, ThreadFeedTone.right)
              : ThreadFeed(
                  l10n.threadFeedRight(text, answered + 2),
                  ThreadFeedTone.right,
                ),
        );
      case 'WRONG':
        final ladder = readLockoutSeconds(widget.battle.publicConfig);
        final seconds = findLockoutSeconds(ladder, memory.wrongAnswers);
        memory.wrongAnswers++;
        final next = findLockoutSeconds(ladder, memory.wrongAnswers);
        _showFeed(
          round.roundNo,
          ThreadFeed(
            seconds == null || next == null
                ? l10n.threadFeedLockedOut
                : room.isJumping
                ? l10n.threadFeedWrongJump(seconds)
                : l10n.threadFeedWrong(seconds, next),
            ThreadFeedTone.wrong,
          ),
        );
      case 'LOCKED_OUT':
        _showFeed(
          round.roundNo,
          ThreadFeed(l10n.threadFeedLockedOut, ThreadFeedTone.wrong),
        );
    }
  }

  Future<void> _jump(ThreadRound round) async {
    final room = round.yourRoom;
    if (room == null || _isJumpSending) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _isJumpSending = true);
    try {
      final result = await ref
          .read(battleSessionProvider.notifier)
          .thread
          .jump(room.room);
      if (mounted && result is BattleCommandAccepted) {
        _showFeed(
          round.roundNo,
          ThreadFeed(l10n.threadFeedJump, ThreadFeedTone.jump),
        );
      }
    } finally {
      if (mounted) setState(() => _isJumpSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.battle.currentRound;
    if (round is ThreadRound && !round.isClosed) {
      return ThreadLiveView(
        battle: widget.battle,
        round: round,
        memory: _memoryOf(round.roundNo),
        feed: _feedRoundNo == round.roundNo ? _feed : null,
        onAnswer: (text) => unawaited(_answer(round, text)),
        onJump: _isJumpSending ? null : () => unawaited(_jump(round)),
      );
    }
    return ThreadFinishedView(
      battle: widget.battle,
      jumpedFromRoomByRound: {
        for (final MapEntry(:key, :value) in _memories.entries)
          key: ?value.jumpedFromRoom,
      },
      onReportQuestion: widget.onReportQuestion,
    );
  }
}
