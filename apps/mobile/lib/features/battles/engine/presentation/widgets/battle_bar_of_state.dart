import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/confirm_sheet.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/points_flight_scope.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The [BattleBar] of the battle as the server last described it: the two players and their
/// points, the current game and round, and the segment dots.
class BattleBarOfState extends ConsumerWidget {
  const BattleBarOfState({required this.battle, this.roundLabel, super.key});

  final BattleState battle;

  /// Replaces the round or segment number, for a phase before round 1 ("مين يبدأ؟").
  final String? roundLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    BattleBarSide sideOf(BattlePlayer? player) => BattleBarSide(
      initials: findInitialsOfName(player?.displayName ?? ''),
      name: player?.displayName ?? '',
      // Points still flying to the bar are not counted yet (games UX pass §10.1).
      score: player == null
          ? 0
          : PointsFlightScope.findShownScore(
              context,
              player.participantId,
              battle.scores[player.participantId] ?? 0,
            ),
      participantId: player?.participantId,
      isBot: player?.kind == BattlePlayerKind.bot,
      avatarUrl: player?.avatarUrl,
    );
    final roundNo = battle.currentRound?.roundNo;
    return BattleBar(
      me: sideOf(findMyPlayer(battle)).withName(l10n.battleYou),
      rival: sideOf(findRivalPlayer(battle)),
      gameName: describeGameGuide(battle.gameType, l10n).name,
      roundLabel:
          roundLabel ??
          (roundNo == null
              ? l10n.battleSegmentNumber(battle.currentSegmentNo)
              : l10n.battleRoundNumber(roundNo)),
      segmentCount: battle.segments.isEmpty ? 1 : battle.segments.length,
      segmentNo: battle.currentSegmentNo,
      onExit: battle.isFinished
          ? null
          : () => unawaited(_askAndLeave(context, ref)),
    );
  }
}

/// Asks, then leaves the battle for good and goes back to the arena.
Future<void> _askAndLeave(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  // The bar goes away with the battle, so ask the router before.
  final router = GoRouter.of(context);
  final isRoom = ref.read(battleSessionProvider).battle?.isRoomBattle ?? false;
  final leaves = await askToConfirm(
    context,
    title: l10n.battleExitTitle,
    body: isRoom ? l10n.battleExitRoomBody : l10n.battleExitBody,
    stayLabel: l10n.battleExitStayButton,
    goLabel: l10n.battleExitGoButton,
  );
  if (!leaves || !context.mounted) return;
  await ref.read(battleSessionProvider.notifier).leaveRunningBattle();
  router.go(AppRoutes.play);
}

extension on BattleBarSide {
  BattleBarSide withName(String name) => BattleBarSide(
    initials: initials,
    name: name,
    score: score,
    isBot: isBot,
    avatarUrl: avatarUrl,
    participantId: participantId,
  );
}
