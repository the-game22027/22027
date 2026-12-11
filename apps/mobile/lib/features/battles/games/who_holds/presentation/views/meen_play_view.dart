import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_my_card_strip.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_play_parts.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_play_status.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_play_table.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_star_dialog.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live table screen (`MeenPlay.dc.html`): play, locked, right, caught, survived, star.
class MeenPlayView extends StatefulWidget {
  const MeenPlayView({
    required this.battle,
    required this.round,
    required this.onGuess,
    required this.onRepick,
    required this.onShowCondition,
    required this.onEndMatch,
    required this.onDismissStar,
    this.roomCode,
    this.lastWrongGuess,
    this.initialTargetId,
    super.key,
  });

  final BattleState battle;
  final WhoHoldsRound round;
  final String? roomCode;
  final String? lastWrongGuess;
  final String? initialTargetId;
  final void Function(String targetId, int cardNo, String text) onGuess;
  final ValueChanged<String> onRepick;
  final ValueChanged<int> onShowCondition;
  final VoidCallback onEndMatch;
  final VoidCallback onDismissStar;

  @override
  State<MeenPlayView> createState() => _MeenPlayViewState();
}

class _MeenPlayViewState extends State<MeenPlayView> {
  String? _targetId;
  bool _preferRepickInput = true;

  @override
  void initState() {
    super.initState();
    _targetId = widget.initialTargetId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = widget.round;
    final youId = widget.battle.youParticipantId;
    final mySeat = round.seatOf(youId);
    final rivals = [
      for (final player in meenOrderedPlayers(widget.battle))
        if (player.participantId != youId &&
            round.seatOf(player.participantId).state != WhoHoldsSeatState.left)
          player.participantId,
    ];
    final validTarget = _targetId != null && round.cardOf(_targetId!) != null
        ? _targetId
        : null;
    final needsRepick =
        round.pendingConditions != null &&
        round.pendingConditions!.isRepick &&
        mySeat.state == WhoHoldsSeatState.picking;
    final isChoosingRepick =
        round.pendingConditions != null &&
        mySeat.state == WhoHoldsSeatState.choosing;
    final showRepickInBar =
        needsRepick && (_preferRepickInput || validTarget == null);

    return ServerClockSelector<bool>(
      select: (now) =>
          round.lockedUntil != null && round.lockedUntil!.isAfter(now),
      builder: (context, isLocked) {
        final (bannerText, bannerTone, worldMode) = describeMeenPlayStatus(
          l10n: l10n,
          battle: widget.battle,
          round: round,
          isLocked: isLocked,
          lastWrongGuess: widget.lastWrongGuess,
        );
        final scaffold = BattleScaffold(
          world: MeenWorld(
            mode: worldMode,
            presence: worldMode == MeenMode.play
                ? WorldPresence.faint
                : WorldPresence.full,
          ),
          bar: RoomBar(
            gameName: l10n.playWhoHoldsName,
            roundLabel: l10n.whoHoldsPlayRoundLabel(round.starAt),
            roomCode: widget.roomCode,
            seats: buildMeenRoomBarSeats(
              widget.battle,
              youLabel: l10n.battleYou,
              round: round,
              focusedId: validTarget,
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MatchSpacing.large,
                  vertical: MatchSpacing.small,
                ),
                child: MeenStatusBanner(
                  text: bannerText,
                  tone: bannerTone,
                  nextFlipAt: bannerTone == MeenBannerTone.neutral
                      ? round.nextFlipAt
                      : null,
                  isHost: round.isHost(youId),
                  onEndMatch: widget.onEndMatch,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MatchSpacing.large,
                  ),
                  itemCount: rivals.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: MatchSpacing.small),
                  itemBuilder: (context, index) => buildMeenRivalCard(
                    battle: widget.battle,
                    round: round,
                    rivalId: rivals[index],
                    activeTargetId: validTarget,
                    l10n: l10n,
                    onSelectTarget: () => setState(() {
                      _targetId = rivals[index];
                      _preferRepickInput = false;
                    }),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MatchSpacing.large,
                  vertical: MatchSpacing.small,
                ),
                child: MeenMyCardStrip(
                  myCard: round.myCard,
                  pendingConditions: round.pendingConditions,
                  isChoosingRepick: isChoosingRepick,
                  onChooseCondition: widget.onShowCondition,
                  onTapStrip: needsRepick ? _focusRepick : null,
                ),
              ),
            ],
          ),
          answerBar: buildMeenPlayAnswerBar(
            l10n: l10n,
            battle: widget.battle,
            round: round,
            validTarget: validTarget,
            isLocked: isLocked,
            showRepickInBar: showRepickInBar,
            onRepick: widget.onRepick,
            onGuess: widget.onGuess,
          ),
        );
        return round.starMoment == null
            ? scaffold
            : Stack(
                children: [
                  scaffold,
                  Positioned.fill(
                    child: MeenStarDialog(
                      battle: widget.battle,
                      round: round,
                      moment: round.starMoment!,
                      onContinue: widget.onDismissStar,
                    ),
                  ),
                ],
              );
      },
    );
  }

  void _focusRepick() => setState(() => _preferRepickInput = true);
}
