import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/actions/grid_actions.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_live_round_view.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_world.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_reveal_reader.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_round_result_view.dart';

/// Live screen of `GRID` (إكس أو, `GridMyTurn.dc.html`, `GridRivalMissed.dc.html`, `GridResult.dc.html`).
/// The round's end is the board itself with a headline over it (games UX pass §11.1). Haptics
/// follow the server's events: my claim `yes`, the rival's `thud`, my miss `no`, my turn `thud`.
class GridScreen extends ConsumerStatefulWidget {
  const GridScreen({
    required this.battle,
    this.initialClaimedNames = const {},
    this.lastBoardSnapshot,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final Map<GridCell, String> initialClaimedNames;
  final GridRound? lastBoardSnapshot;
  final ValueChanged<String>? onReportQuestion;

  @override
  ConsumerState<GridScreen> createState() => _GridScreenState();
}

class _GridScreenState extends ConsumerState<GridScreen> {
  StreamSubscription<BattleServerEvent>? _subscription;
  late Map<GridCell, String> _claimedNames;
  final Set<String> _reportedQuestionIds = {};
  GridRound? _cachedRound;
  GridCell? _selectedCell;
  GridCell? _justClaimedCell;

  @override
  void initState() {
    super.initState();
    _claimedNames = {...widget.initialClaimedNames};
    _cachedRound = widget.lastBoardSnapshot;
    if (widget.battle.currentRound case final GridRound live) {
      _cachedRound = live;
    }
    _subscription = ref
        .read(battleSocketConnectionProvider)
        .events
        .listen(_onServerEvent);
  }

  @override
  void didUpdateWidget(covariant GridScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lastBoardSnapshot != oldWidget.lastBoardSnapshot &&
        widget.battle.currentRound == null) {
      _cachedRound = widget.lastBoardSnapshot;
      _claimedNames = {...widget.initialClaimedNames};
    }
    if (widget.battle.currentRound case final GridRound live) {
      final before = _cachedRound;
      if (before != null && before.roundNo != live.roundNo) {
        _claimedNames = {...widget.initialClaimedNames};
        _selectedCell = null;
        _justClaimedCell = null;
      }
      final me = widget.battle.youParticipantId;
      if (live.turnParticipantId == me && before?.turnParticipantId != me) {
        playThudHaptic();
      }
      _cachedRound = live;
    }
  }

  void _onServerEvent(BattleServerEvent event) {
    if (!mounted) return;
    final me = widget.battle.youParticipantId;
    switch (event) {
      case GridCellClaimed():
        event.participantId == me ? playYesHaptic() : playThudHaptic();
        setState(() {
          _claimedNames[event.cell] = event.player.name;
          _justClaimedCell = event.cell;
        });
      case GridTurnMissed(:final participantId, :final wasSkipped)
          when participantId == me && !wasSkipped:
        playNoHaptic();
      default:
        break;
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  GridCell? _resolveSelectedCell(GridRound round) {
    if (_selectedCell != null && round.cellOwners[_selectedCell] == null) {
      return _selectedCell;
    }
    for (var r = 0; r < round.rows.length; r++) {
      for (var c = 0; c < round.cols.length; c++) {
        final cell = GridCell(row: r, col: c);
        if (round.cellOwners[cell] == null) return cell;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final battle = widget.battle;
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    final current = battle.currentRound;

    if (current is GridRound) {
      return GridLiveRoundView(
        battle: battle,
        round: current,
        youId: youId,
        rivalName: rivalName,
        claimedNames: _claimedNames,
        activeCell: _resolveSelectedCell(current),
        justClaimedCell: _justClaimedCell,
        actions: ref.read(battleSessionProvider.notifier).grid,
        onSelectCell: (cell) => setState(() => _selectedCell = cell),
      );
    }

    final ended = battle.finishedRounds.lastOrNull;
    final board = _cachedRound ?? widget.lastBoardSnapshot;
    if (ended == null) {
      return BattleScaffold(
        world: const GridNightWorld(),
        bar: BattleBarOfState(battle: battle),
        body: const SizedBox.shrink(),
      );
    }
    return GridRoundResultView(
      battle: battle,
      revealed: tryReadGridReveal(
        ended: ended,
        youId: youId,
        rivalId: rival?.participantId,
      ),
      roundNo: ended.roundNo,
      board: board,
      claimedNames: _claimedNames,
      rivalName: rivalName,
      reportedQuestionIds: _reportedQuestionIds,
      onReportQuestion: widget.onReportQuestion == null
          ? null
          : (questionId) {
              widget.onReportQuestion!(questionId);
              setState(() => _reportedQuestionIds.add(questionId));
            },
    );
  }
}
