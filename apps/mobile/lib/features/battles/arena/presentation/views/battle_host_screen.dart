import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_view.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_final_whistle_strip.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_overlay.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/first_mover_view.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_view.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/segment_intro_view.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/points_flight_overlay.dart';
import 'package:the_game/features/battles/games/game_screens.dart';

/// One screen for the whole battle, switching on what the server says (CLAUDE.md §2.6): the
/// opponent found, rock-paper-scissors, a segment's intro, the game, then the final whistle.
///
/// When the battle completes, the game stays on its last round's result under «صفارة النهاية»
/// (games UX pass §10.2), so that round is never skipped; the final whistle opens on a tap or
/// after [BattleFinalWhistleStrip.showFor].
class BattleHostScreen extends ConsumerStatefulWidget {
  const BattleHostScreen({super.key});

  @override
  ConsumerState<BattleHostScreen> createState() => _BattleHostScreenState();
}

class _BattleHostScreenState extends ConsumerState<BattleHostScreen> {
  bool _isShowingFinalScore = false;
  Timer? _finalWhistleTimer;

  void _showFinalScore() {
    _finalWhistleTimer?.cancel();
    if (mounted && !_isShowingFinalScore) {
      setState(() => _isShowingFinalScore = true);
    }
  }

  @override
  void dispose() {
    _finalWhistleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final battle = ref.watch(
      battleSessionProvider.select((session) => session.battle),
    );
    if (battle == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.play);
      });
      return const Scaffold(body: Center(child: LoadingCards(count: 1)));
    }
    final isLastRoundShowing = _isLastRoundShowing(battle);
    if (isLastRoundShowing) {
      _finalWhistleTimer ??= Timer(
        BattleFinalWhistleStrip.showFor,
        _showFinalScore,
      );
    }
    return PopScope(
      // Leaving a live battle forfeits it: only the end screen lets the player out.
      canPop: battle.isFinished,
      // One overlay for every phase, so a round's points keep flying while the screen changes.
      child: PointsFlightOverlay(
        battle: battle,
        child: isLastRoundShowing
            ? BattleHoldOverlay(
                battle: battle,
                onShowFinalScore: _showFinalScore,
                child: buildGameScreen(battle),
              )
            : _buildPhase(battle),
      ),
    );
  }

  /// A completed battle shows its last round first, unless the game ends on its own screen.
  bool _isLastRoundShowing(BattleState battle) =>
      battle.phase == BattlePhase.completed &&
      !_isShowingFinalScore &&
      battle.finishedRounds.isNotEmpty &&
      !_hasOwnEndScreen(battle);

  Widget _buildPhase(BattleState battle) => switch (battle.phase) {
    BattlePhase.waitingReady => MatchFoundView(battle: battle),
    BattlePhase.pickingFirst => FirstMoverView(battle: battle),
    BattlePhase.inProgress
        when battle.roundsStartedInSegment == 0 &&
            battle.gameType == GameType.whoHolds =>
      BattleHoldOverlay(battle: battle, child: buildGameScreen(battle)),
    BattlePhase.inProgress when battle.roundsStartedInSegment == 0 =>
      SegmentIntroView(battle: battle),
    // Between rounds the «نكمل» strip sits over the game's result (`08` §2.5).
    BattlePhase.inProgress => BattleHoldOverlay(
      battle: battle,
      child: buildGameScreen(battle),
    ),
    BattlePhase.completed when _hasOwnEndScreen(battle) => buildGameScreen(
      battle,
    ),
    BattlePhase.completed ||
    BattlePhase.cancelled ||
    BattlePhase.endedWhileAway => BattleEndView(battle: battle),
  };
}

/// انفرادة ومين معاه؟ end on their own screens, keeping the same exits.
bool _hasOwnEndScreen(BattleState battle) =>
    battle.gameType == GameType.exclusive ||
    battle.gameType == GameType.whoHolds;
