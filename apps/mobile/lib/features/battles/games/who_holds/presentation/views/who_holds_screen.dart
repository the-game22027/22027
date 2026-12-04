import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_end_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_intro_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_pick_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_play_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_world.dart';

/// Live screen of `WHO_HOLDS` (مين معاه؟, `08` §24): intro, pick/choose/ready, play, and end.
class WhoHoldsScreen extends ConsumerStatefulWidget {
  const WhoHoldsScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  ConsumerState<WhoHoldsScreen> createState() => _WhoHoldsScreenState();
}

class _WhoHoldsScreenState extends ConsumerState<WhoHoldsScreen> {
  bool _introDismissed = false;
  WhoHoldsPickResult? _pickRefusal;
  String? _lastWrongGuess;

  @override
  Widget build(BuildContext context) {
    final battle = widget.battle;
    final roomCode = ref.watch(
      battleSessionProvider.select((session) => session.room?.code),
    );
    final actions = ref.read(battleSessionProvider.notifier).whoHolds;
    final round = battle.currentRound is WhoHoldsRound
        ? battle.currentRound! as WhoHoldsRound
        : null;

    if (battle.isFinished || round?.phase == WhoHoldsPhase.ended) {
      final summary = _resolveEndSummary(battle, round);
      return MeenEndView(
        battle: battle,
        summary: summary,
        roomCode: roomCode,
        onPlayAnother: () => context.go(AppRoutes.play),
        onBackToRoom: () => context.go(PlayPaths.lobby),
      );
    }

    if (round == null) {
      if (battle.roundsStartedInSegment == 0) {
        return MeenIntroView(
          battle: battle,
          roomCode: roomCode,
          onStartPick: () => setState(() => _introDismissed = true),
        );
      }
      return BattleScaffold(
        world: const MeenWorld(mode: MeenMode.calm),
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

    final myState = round.seatOf(battle.youParticipantId).state;
    if (round.phase == WhoHoldsPhase.picking &&
        !_introDismissed &&
        myState == WhoHoldsSeatState.picking &&
        round.myCard == null &&
        _pickRefusal == null) {
      return MeenIntroView(
        battle: battle,
        roomCode: roomCode,
        flipSeconds: (round.flipMs / 1000).round(),
        wrongLockSeconds: (round.wrongLockMs / 1000).round(),
        starAt: round.starAt,
        onStartPick: () => setState(() => _introDismissed = true),
      );
    }

    if (round.phase == WhoHoldsPhase.picking) {
      return MeenPickView(
        battle: battle,
        round: round,
        roomCode: roomCode,
        refusal: _pickRefusal,
        onPick: (text) => _handlePick(actions, text),
        onShowCondition: (index) async {
          await actions.showCondition(index);
        },
      );
    }

    return MeenPlayView(
      battle: battle,
      round: round,
      roomCode: roomCode,
      lastWrongGuess: _lastWrongGuess,
      onGuess: (targetId, cardNo, text) =>
          _handleGuess(actions, targetId, cardNo, text),
      onRepick: (text) => _handlePick(actions, text),
      onShowCondition: (index) async {
        await actions.showCondition(index);
      },
      onEndMatch: () async {
        await actions.endMatch();
      },
      onDismissStar: actions.dismissStarMoment,
    );
  }

  Future<void> _handlePick(WhoHoldsActions actions, String text) async {
    final result = await actions.pickCard(text);
    if (!mounted) return;
    setState(() => _pickRefusal = result.accepted ? null : result);
  }

  Future<void> _handleGuess(
    WhoHoldsActions actions,
    String targetId,
    int cardNo,
    String text,
  ) async {
    final result = await actions.guessCard(
      targetId: targetId,
      cardNo: cardNo,
      text: text,
    );
    if (!mounted) return;
    setState(() {
      _lastWrongGuess = result.verdict == 'WRONG' ? text : null;
    });
  }

  WhoHoldsEndSummary _resolveEndSummary(
    BattleState battle,
    WhoHoldsRound? round,
  ) {
    if (round?.endSummary != null) return round!.endSummary!;
    for (final ended in battle.finishedRounds.reversed) {
      if (ended.reveal.containsKey('players')) {
        return readWhoHoldsEndSummary(
          ended.reveal,
          endReason: battle.completion?.endReason,
        );
      }
    }
    return WhoHoldsEndSummary(
      cards: const [],
      players: const [],
      endReason: battle.completion?.endReason,
    );
  }
}
