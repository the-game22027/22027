import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/actions/forged_actions.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_forge_picking.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_forge_bar.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_play_body.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_status_strip.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// `ForgedForge` and `ForgedRejected`: the true card going to your rival. Tap a name and type
/// the lie, swap a starter with a bench player of his line (drag him, or the substitute button
/// then the starter), or send it clean once a match. The server judges the lie (`08` §26.3).
class ForgedForgeView extends StatefulWidget {
  const ForgedForgeView({
    required this.battle,
    required this.round,
    required this.card,
    required this.rivalName,
    required this.actions,
    super.key,
  });

  final BattleState battle;
  final ForgedRound round;
  final ForgedCard card;
  final String rivalName;
  final ForgedActions actions;

  @override
  State<ForgedForgeView> createState() => _ForgedForgeViewState();
}

class _ForgedForgeViewState extends State<ForgedForgeView>
    with ForgedForgePicking {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = widget.round;
    final card = widget.card;
    final rival = widget.rivalName;
    final myForge = round.myForge;
    final isRivalDone = round.doneParticipantIds.any(
      (id) => id != widget.battle.youParticipantId,
    );
    final forgeMs = (widget.battle.publicConfig['forgeMs'] as num?)?.toInt();
    final selected = myForge == null ? selectedSlotId : null;
    final pending = myForge == null ? pendingForge : null;
    // While a change waits for «ابعت», the card shows it and nothing else can be picked.
    final isPicking = myForge == null && pending == null;
    final marks = ForgedCardMarks(
      selectedSlotId: myForge?.slotId ?? pending?.slotId ?? selected,
      shownNames: {
        if (myForge case ForgedMyForge(:final slotId?, :final lie?))
          slotId: lie,
        if (pending != null) pending.slotId: pending.player,
      },
      tappableSlotIds: {
        ...round.forgeableSlotIds,
        for (final team in ForgedTeam.values)
          ?findCaptainStarterSlotId(card, team),
      },
      onTapSlot: isPicking ? pickSlot : null,
      benchSwap: isPicking
          ? ForgedBenchSwap(
              picked: benchPick,
              startersLine: selected == null
                  ? null
                  : findStarterOf(selected)?.line,
              armbandSide: armbandSide,
              onPickBench: pickBench,
              onSwap: swapFromBench,
              onMoveArmband: dropArmband,
            )
          : null,
    );
    return BattleScaffold(
      world: ForgedWorld(
        mode: ForgedMode.forge,
        stampText: l10n.playForgedName,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: widget.battle),
      body: ForgedPlayBody(
        top: ForgedStatusStrip(
          phaseLabel: l10n.forgedPhaseForge(rival),
          isForging: true,
          rivalLine: isRivalDone
              ? l10n.forgedRivalForged(rival)
              : l10n.forgedRivalForging(rival),
          isRivalDone: isRivalDone,
          deadline: round.forgeDeadlineAt,
        ),
        card: ForgedCardView(
          card: card,
          marks: marks,
          edge: NightMatchColors.accent.withValues(alpha: .40),
          semanticLabel: l10n.forgedCardLabelForge(rival),
        ),
      ),
      answerBar: ForgedForgeBar(
        round: round,
        card: card,
        rivalName: rival,
        selectedSlotId: selected,
        isStarterPicked: selected != null && findStarterOf(selected) != null,
        isArmbandPicked: armbandSide != null && myForge == null,
        pendingMessage: switch (pending) {
          null => null,
          final p when p.isArmband => l10n.forgedConfirmArmband(
            p.outName,
            p.player.name,
          ),
          final p => l10n.forgedConfirmSwap(p.player.name, p.outName),
        },
        onConfirm: confirmPending,
        benchPick: myForge == null ? benchPick : null,
        error: forgeError,
        totalTime: forgeMs == null ? null : Duration(milliseconds: forgeMs),
        onForgeName: (slotId, text) =>
            settleForge(widget.actions.forgeName(slotId, text), slotId),
        onForgeScore: (home, away) => settleForge(
          widget.actions.forgeScore(home, away),
          forgedScoreSlotId,
        ),
        onCancel: cancelPick,
        onSendClean: widget.actions.sendCardClean,
      ),
    );
  }
}
