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
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_forge_bar.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_play_body.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_status_strip.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';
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

class _ForgedForgeViewState extends State<ForgedForgeView> {
  String? _selectedSlotId;
  ForgedBenchPlayer? _benchPick;
  String? _error;

  ForgedStarter? _starterOf(String slotId) => ForgedTeam.values
      .expand((team) => widget.card.lineupOf(team).starters)
      .where((starter) => starter.slotId == slotId)
      .firstOrNull;

  /// A tapped name: with a bench player picked, the starter he replaces; the captain's name is
  /// his armband; anything else is picked for typing.
  void _pick(String tapped) {
    if (_benchPick case final bench? when _starterOf(tapped) != null) {
      _swap(tapped, bench);
      return;
    }
    final captainTeam = ForgedTeam.values
        .where((team) => findCaptainStarterSlotId(widget.card, team) == tapped)
        .firstOrNull;
    final slotId = captainTeam == null
        ? tapped
        : ForgedCard.captainSlotIdOf(captainTeam);
    setState(() {
      _selectedSlotId = _selectedSlotId == slotId ? null : slotId;
      _benchPick = null;
      _error = null;
    });
  }

  /// The substitute button on a bench player: with a starter picked, he comes on for him;
  /// otherwise he waits for the starter (tapping him again lets him go).
  void _pickBench(ForgedBenchPlayer bench) {
    final starter = _selectedSlotId == null
        ? null
        : _starterOf(_selectedSlotId!);
    if (starter != null) {
      _swap(starter.slotId, bench);
      return;
    }
    setState(() {
      final isSame = _benchPick?.player.entityId == bench.player.entityId;
      _benchPick = isSame ? null : bench;
      _selectedSlotId = null;
      _error = null;
    });
  }

  void _cancel() => setState(() {
    _selectedSlotId = null;
    _benchPick = null;
    _error = null;
  });

  Future<void> _settle(Future<ForgedForgeOutcome> sent, String slotId) async {
    final outcome = await sent;
    if (!mounted) return;
    final error = ForgedTexts.of(
      context,
    ).forgeError(outcome, widget.card, slotId);
    setState(() {
      _error = error;
      if (error == null) {
        _selectedSlotId = null;
        _benchPick = null;
      }
    });
  }

  void _swap(String slotId, ForgedBenchPlayer bench) =>
      _settle(widget.actions.forgeFromBench(slotId, bench.player), slotId);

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
    final selected = myForge == null ? _selectedSlotId : null;
    final marks = ForgedCardMarks(
      selectedSlotId: myForge?.slotId ?? selected,
      shownNames: {
        if (myForge case ForgedMyForge(:final slotId?, :final lie?))
          slotId: lie,
      },
      tappableSlotIds: {
        ...round.forgeableSlotIds,
        for (final team in ForgedTeam.values)
          ?findCaptainStarterSlotId(card, team),
      },
      onTapSlot: myForge == null ? _pick : null,
      benchSwap: myForge == null
          ? ForgedBenchSwap(
              picked: _benchPick,
              startersLine: selected == null
                  ? null
                  : _starterOf(selected)?.line,
              onPickBench: _pickBench,
              onSwap: _swap,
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
        isStarterPicked: selected != null && _starterOf(selected) != null,
        benchPick: myForge == null ? _benchPick : null,
        error: _error,
        totalTime: forgeMs == null ? null : Duration(milliseconds: forgeMs),
        onForgeName: (slotId, text) =>
            _settle(widget.actions.forgeName(slotId, text), slotId),
        onForgeScore: (home, away) =>
            _settle(widget.actions.forgeScore(home, away), forgedScoreSlotId),
        onCancel: _cancel,
        onSendClean: widget.actions.sendCardClean,
      ),
    );
  }
}
