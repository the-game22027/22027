import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_view.dart';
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
class BattleHostScreen extends ConsumerWidget {
  const BattleHostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final battle = ref.watch(
      battleSessionProvider.select((session) => session.battle),
    );
    if (battle == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.play);
      });
      return const Scaffold(body: Center(child: LoadingCards(count: 1)));
    }
    return PopScope(
      // Leaving a live battle forfeits it: only the end screen lets the player out.
      canPop: battle.isFinished,
      // One overlay for every phase, so a round's points keep flying while the screen changes.
      child: PointsFlightOverlay(battle: battle, child: _buildPhase(battle)),
    );
  }

  Widget _buildPhase(BattleState battle) => switch (battle.phase) {
    BattlePhase.waitingReady => MatchFoundView(battle: battle),
    BattlePhase.pickingFirst => FirstMoverView(battle: battle),
    BattlePhase.inProgress
        when battle.roundsStartedInSegment == 0 &&
            battle.gameType == GameType.whoHolds =>
      _withHold(battle, buildGameScreen(battle)),
    BattlePhase.inProgress when battle.roundsStartedInSegment == 0 =>
      SegmentIntroView(battle: battle),
    BattlePhase.inProgress => _withHold(battle, buildGameScreen(battle)),
    // انفرادة ومين معاه؟ end on their own screens, keeping the same exits.
    BattlePhase.completed
        when battle.gameType == GameType.exclusive ||
            battle.gameType == GameType.whoHolds =>
      buildGameScreen(battle),
    BattlePhase.completed ||
    BattlePhase.cancelled ||
    BattlePhase.endedWhileAway => BattleEndView(battle: battle),
  };

  /// Between rounds the «نكمل» strip sits over the game's result (`08` §2.5).
  Widget _withHold(BattleState battle, Widget screen) =>
      BattleHoldOverlay(battle: battle, child: screen);
}
