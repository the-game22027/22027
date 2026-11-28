import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/lineup/domain/events/lineup_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/presentation/actions/lineup_actions.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_event_feed.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_feed_bar.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_finished_round_view.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_live_round_view.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_reveal_reader.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live screen of `LINEUP` (التشكيلة, `design/preview/project/LineupPlay.dc.html` & `LineupResult.dc.html`).
class LineupScreen extends ConsumerStatefulWidget {
  const LineupScreen({required this.battle, this.onReportQuestion, super.key});

  final BattleState battle;
  final ValueChanged<String>? onReportQuestion;

  @override
  ConsumerState<LineupScreen> createState() => _LineupScreenState();
}

class _LineupScreenState extends ConsumerState<LineupScreen> {
  StreamSubscription<BattleServerEvent>? _subscription;
  final Map<int, LineupRoundMemory> _memories = {};
  final Map<int, Map<String, int>> _wrongAccusations = {};
  LineupEvent? _latestFeedbackEvent;
  LineupFeedEntry? _rejectionFeed;
  int? _feedbackRoundNo;
  bool _showFullSegmentResult = false;

  @override
  void initState() {
    super.initState();
    _rememberCurrentRound();
    _subscription = ref
        .read(battleSocketConnectionProvider)
        .events
        .listen(_onServerEvent);
  }

  @override
  void didUpdateWidget(covariant LineupScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rememberCurrentRound();
    if (widget.battle.currentRound != null &&
        oldWidget.battle.currentRound == null) {
      _showFullSegmentResult = false;
      _latestFeedbackEvent = null;
      _rejectionFeed = null;
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _rememberCurrentRound() {
    final round = widget.battle.currentRound;
    if (round is! LineupRound) return;
    _memories.putIfAbsent(
      round.roundNo,
      () => LineupRoundMemory(
        title: round.title,
        specs: [for (final slot in round.slots) slot.spec],
        shownIds: {for (final entity in round.shown) entity.entityId},
      ),
    );
  }

  void _onServerEvent(BattleServerEvent event) {
    if (!mounted || event is! LineupEvent) return;
    final youId = widget.battle.youParticipantId;
    final rivalName = findRivalPlayer(widget.battle)?.displayName ?? '';
    switch (event) {
      case LineupWrongName(:final roundNo, :final participantId, :final player):
        if (player != null) {
          final who = participantId == youId
              ? AppLocalizations.of(context).battleYou
              : rivalName;
          _memories[roundNo]?.wrongEntries.add('${player.name} ($who)');
        }
        setState(() {
          _latestFeedbackEvent = event;
          _feedbackRoundNo = roundNo;
          _rejectionFeed = null;
        });
      case LineupAccused(:final roundNo, :final participantId, :final isRight):
        if (!isRight) {
          final map = _wrongAccusations.putIfAbsent(roundNo, () => {});
          map[participantId] = (map[participantId] ?? 0) + 1;
        }
        setState(() {
          _latestFeedbackEvent = event;
          _feedbackRoundNo = roundNo;
          _rejectionFeed = null;
        });
      case LineupNamePlaced() || LineupHintsGiven():
        setState(() {
          _latestFeedbackEvent = null;
          _rejectionFeed = null;
        });
      case LineupRoundStarted():
        break;
    }
  }

  Future<void> _submitAnswer(String text) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(battleSessionProvider.notifier)
        .lineup
        .answer(text);
    if (!mounted) return;
    final rejection = describeRejectedAnswerFeed(result, l10n);
    if (rejection != null) setState(() => _rejectionFeed = rejection);
  }

  @override
  Widget build(BuildContext context) {
    final battle = widget.battle;
    final scoring = LineupScoringConfig.fromPublicConfig(battle.publicConfig);
    final current = battle.currentRound;
    if (current is LineupRound) {
      return LineupLiveRoundView(
        battle: battle,
        round: current,
        scoring: scoring,
        wrongAccusations: _wrongAccusations[current.roundNo] ?? const {},
        latestEvent: _feedbackRoundNo == current.roundNo
            ? _latestFeedbackEvent
            : null,
        rejectionFeed: _rejectionFeed,
        onSubmitted: _submitAnswer,
      );
    }
    return LineupFinishedRoundView(
      battle: battle,
      memories: _memories,
      scoring: scoring,
      forceSegmentResult: _showFullSegmentResult,
      onOpenSegmentResult: () => setState(() => _showFullSegmentResult = true),
      onReportQuestion: widget.onReportQuestion,
    );
  }
}
