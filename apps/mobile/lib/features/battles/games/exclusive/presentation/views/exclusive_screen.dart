import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal_reader.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_room_summary.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/actions/exclusive_actions.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_end_view.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_pick_view.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_reveal_view.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_write_view.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/stage_world.dart';

/// The live screen of `EXCLUSIVE` (انفرادة, `08` §23): the captain's pick, everyone writing, the
/// reveal, and the room's result. It shows what the server sent and nothing else.
class ExclusiveScreen extends ConsumerWidget {
  const ExclusiveScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomCode = ref.watch(
      battleSessionProvider.select((session) => session.room?.code),
    );
    final actions = ref.read(battleSessionProvider.notifier).exclusive;
    final reveals = _readFinishedReveals(battle.finishedRounds);
    if (battle.isFinished) {
      return ExclusiveEndView(
        battle: battle,
        summary: summarizeExclusiveRounds([
          for (final (_, reveal) in reveals) reveal,
        ]),
        roomCode: roomCode,
        onPlayAnother: () => context.go(AppRoutes.play),
        onBackToRoom: () => context.go(PlayPaths.lobby),
      );
    }
    switch (battle.currentRound) {
      case final ExclusiveRound round
          when round.phase == ExclusivePhase.picking:
        return ExclusivePickView(
          key: ValueKey('pick-${round.roundNo}'),
          battle: battle,
          round: round,
          roomCode: roomCode,
          onPickList: (list) async {
            await actions.pickList(list);
          },
        );
      case final ExclusiveRound round
          when round.phase == ExclusivePhase.writing:
        return ExclusiveWriteView(
          key: ValueKey('write-${round.roundNo}'),
          battle: battle,
          round: round,
          roomCode: roomCode,
          onWriteName: (slot, text) async =>
              await actions.writeName(slot, text) is BattleCommandAccepted,
          onReadFriend: (targetId, text) async =>
              await actions.readFriend(targetId, text) is BattleCommandAccepted,
          onClearSlot: (slot) async {
            await actions.clearSlot(slot);
          },
          onLock: () async {
            await actions.lockEntries();
          },
        );
      case final ExclusiveRound round when round.reveal != null:
        return ExclusiveRevealView(
          key: ValueKey('reveal-${round.roundNo}'),
          battle: battle,
          reveal: round.reveal!,
          roundNo: round.roundNo,
          roomCode: roomCode,
          isPlayedLive: false,
        );
    }
    final (lastRoundNo, lastReveal) = reveals.lastOrNull ?? (0, null);
    if (lastReveal != null) {
      return ExclusiveRevealView(
        key: ValueKey('reveal-$lastRoundNo'),
        battle: battle,
        reveal: lastReveal,
        roundNo: lastRoundNo,
        roomCode: roomCode,
      );
    }
    return BattleScaffold(
      world: const StageWorld(mode: StageMode.calm),
      bar: RoomBar(
        gameName: '',
        roundLabel: '',
        roomCode: roomCode,
        seats: const [],
      ),
      body: const Padding(
        padding: EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
        child: LoadingCards(count: 2),
      ),
    );
  }
}

/// The reveals of the rounds already finished, with their numbers, oldest first. A finished
/// round of another game has no `rows` and is skipped.
List<(int, ExclusiveReveal)> _readFinishedReveals(List<RoundEnded> rounds) => [
  for (final ended in rounds)
    if (ended.reveal.containsKey('rows'))
      (ended.roundNo, readExclusiveReveal(ended.reveal)),
];
