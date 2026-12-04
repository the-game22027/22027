import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_pick_body.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_pick_footer.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_pick_parts.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Pre-match pick screen (`write`, `rejected`, `choose`, `ready`, `MeenPick.dc.html`).
class MeenPickView extends StatefulWidget {
  const MeenPickView({
    required this.battle,
    required this.round,
    required this.onPick,
    required this.onShowCondition,
    this.roomCode,
    this.refusal,
    this.initialSelectedCondition,
    super.key,
  });

  final BattleState battle;
  final WhoHoldsRound round;
  final String? roomCode;
  final WhoHoldsPickResult? refusal;
  final int? initialSelectedCondition;
  final ValueChanged<String> onPick;
  final ValueChanged<int> onShowCondition;

  @override
  State<MeenPickView> createState() => _MeenPickViewState();
}

class _MeenPickViewState extends State<MeenPickView> {
  int? _selected;

  int get _selectedCondition =>
      _selected ??
      widget.initialSelectedCondition ??
      widget.round.pendingConditions?.broader ??
      0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = widget.round;
    final mySeat = round.seatOf(widget.battle.youParticipantId);
    final conditions =
        round.pendingConditions?.conditions ??
        round.myCard?.conditions ??
        const [];
    final isChoosing =
        mySeat.state == WhoHoldsSeatState.choosing && round.myCard != null;
    final isReady =
        mySeat.state == WhoHoldsSeatState.ready ||
        mySeat.state == WhoHoldsSeatState.onTable;
    final isWriting = !isChoosing && !isReady;
    final chosenIndex = _selectedCondition.clamp(
      0,
      conditions.isEmpty ? 0 : conditions.length - 1,
    );

    return BattleScaffold(
      world: const MeenWorld(mode: MeenMode.pick),
      bar: RoomBar(
        gameName: l10n.playWhoHoldsName,
        roundLabel: l10n.whoHoldsPickRoundLabel,
        roomCode: widget.roomCode,
        seats: buildMeenRoomBarSeats(
          widget.battle,
          youLabel: l10n.battleYou,
          round: round,
          showReadyTicks: true,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(MatchSpacing.large),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isChoosing
                      ? l10n.whoHoldsPickTitleAccepted(round.myCard!.entityName)
                      : isReady
                      ? l10n.whoHoldsPickTitleReady
                      : l10n.whoHoldsPickTitleWrite,
                  style: context.matchText.headline.copyWith(
                    fontSize: 24,
                    color: isWriting
                        ? NightMatchColors.ink
                        : NightMatchColors.yellowCard,
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: NightMatchColors.right,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.whoHoldsPickRoomReadyCount(
                  round.readyCount,
                  round.activeSeatIds.length,
                ),
                style: context.matchText.caption,
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.medium),
          if (isWriting) ...[
            if (conditions.isNotEmpty)
              MeenConditionsGrid(conditions: conditions),
            const SizedBox(height: MatchSpacing.small),
            Text(
              l10n.whoHoldsPickHint,
              style: context.matchText.caption.copyWith(fontSize: 13),
            ),
            if (widget.refusal != null && !widget.refusal!.accepted) ...[
              const SizedBox(height: MatchSpacing.medium),
              MeenRefusalBanner(
                refusal: widget.refusal!,
                conditions: conditions,
              ),
            ],
          ] else
            ...buildMeenChooseOrReadyChildren(
              context: context,
              battle: widget.battle,
              round: round,
              conditions: conditions,
              chosenIndex: chosenIndex,
              isChoosing: isChoosing,
              onSelectCondition: (i) => setState(() => _selected = i),
            ),
        ],
      ),
      answerBar: isWriting
          ? AnswerBar(
              prompt: l10n.whoHoldsPickPrompt,
              placeholder: l10n.whoHoldsPickPlaceholder,
              sendLabel: l10n.whoHoldsPickConfirm,
              deadline: round.pickDeadlineAt,
              totalTime: const Duration(seconds: 60),
              accent: NightMatchColors.yellowCard,
              onSubmitted: widget.onPick,
            )
          : isChoosing
          ? MeenPickFooter(
              hint: l10n.whoHoldsChooseFooterHint,
              buttonLabel: l10n.whoHoldsPickConfirm,
              deadline: round.chooseDeadlineAt,
              totalTime: const Duration(seconds: 8),
              onConfirm: () => widget.onShowCondition(chosenIndex),
            )
          : MeenPickFooter(
              hint: l10n.whoHoldsReadyFooterHint,
              buttonLabel: l10n.whoHoldsReadyWaiting,
            ),
    );
  }
}
