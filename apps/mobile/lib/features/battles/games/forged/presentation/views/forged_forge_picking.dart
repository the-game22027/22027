import 'package:flutter/widgets.dart';

import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/actions/forged_actions.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_forge_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';

/// What you pick while you forge and what it sends: a name to type, a bench player and the
/// starter he replaces, or the captain's armband and the starter who takes it (`08` §26.3).
/// A swap or an armband move shown on the card and waiting for «ابعت»: nothing is sent before.
class ForgedPendingForge {
  const ForgedPendingForge({
    required this.slotId,
    required this.player,
    required this.outName,
  });

  final String slotId;

  /// Who comes on, or who takes the armband.
  final EntityRef player;

  /// Who goes off, or who wore the armband.
  final String outName;

  bool get isArmband => slotId == 'HC' || slotId == 'AC';
}

mixin ForgedForgePicking on State<ForgedForgeView> {
  String? selectedSlotId;
  ForgedBenchPlayer? benchPick;
  ForgedPendingForge? pendingForge;
  String? forgeError;

  ForgedStarter? findStarterOf(String slotId) => ForgedTeam.values
      .expand((team) => widget.card.lineupOf(team).starters)
      .where((starter) => starter.slotId == slotId)
      .firstOrNull;

  /// A tapped name: with a bench player picked, the starter he replaces; the captain's name is
  /// his armband; anything else is picked for typing.
  void pickSlot(String tapped) {
    if (benchPick case final bench? when findStarterOf(tapped) != null) {
      swapFromBench(tapped, bench);
      return;
    }
    final armband = armbandSide;
    final starter = findStarterOf(tapped);
    if (armband != null && starter != null && !starter.isCaptain) {
      moveArmband(tapped);
      return;
    }
    final captainTeam = ForgedTeam.values
        .where((team) => findCaptainStarterSlotId(widget.card, team) == tapped)
        .firstOrNull;
    final slotId = captainTeam == null
        ? tapped
        : ForgedCard.captainSlotIdOf(captainTeam);
    setState(() {
      selectedSlotId = selectedSlotId == slotId ? null : slotId;
      benchPick = null;
      forgeError = null;
    });
  }

  /// The substitute button on a bench player: with a starter picked, he comes on for him;
  /// otherwise he waits for the starter (tapping him again lets him go).
  void pickBench(ForgedBenchPlayer bench) {
    final starter = selectedSlotId == null
        ? null
        : findStarterOf(selectedSlotId!);
    if (starter != null) {
      swapFromBench(starter.slotId, bench);
      return;
    }
    setState(() {
      final isSame = benchPick?.player.entityId == bench.player.entityId;
      benchPick = isSame ? null : bench;
      selectedSlotId = null;
      forgeError = null;
    });
  }

  void cancelPick() => setState(() {
    selectedSlotId = null;
    benchPick = null;
    pendingForge = null;
    forgeError = null;
  });

  /// «ابعت»: the change you looked at on the card goes to the server.
  void confirmPending() {
    final pending = pendingForge;
    if (pending == null) return;
    settleForge(
      widget.actions.forgePlayer(pending.slotId, pending.player),
      pending.slotId,
    );
  }

  void _holdForConfirm(String slotId, EntityRef player) => setState(() {
    pendingForge = ForgedPendingForge(
      slotId: slotId,
      player: player,
      outName: widget.card.findNameOfSlot(slotId)?.name ?? '',
    );
    benchPick = null;
    forgeError = null;
  });

  Future<void> settleForge(
    Future<ForgedForgeOutcome> sent,
    String slotId,
  ) async {
    final outcome = await sent;
    if (!mounted) return;
    final error = ForgedTexts.of(
      context,
    ).forgeError(outcome, widget.card, slotId);
    setState(() {
      forgeError = error;
      pendingForge = null;
      if (error == null) {
        selectedSlotId = null;
        benchPick = null;
      }
    });
  }

  /// A bench player for a starter: shown on the card, sent only with «ابعت».
  void swapFromBench(String slotId, ForgedBenchPlayer bench) =>
      _holdForConfirm(slotId, bench.player);

  /// The side whose armband is picked (`HC` / `AC`), or null.
  ForgedTeam? get armbandSide => switch (selectedSlotId) {
    'HC' => ForgedTeam.home,
    'AC' => ForgedTeam.away,
    _ => null,
  };

  /// The armband goes to [starterSlotId], a starter of the picked side (`08` §26.3).
  void moveArmband(String starterSlotId) {
    final captainSlotId = selectedSlotId;
    final starter = findStarterOf(starterSlotId);
    if (captainSlotId == null || starter == null) return;
    _holdForConfirm(captainSlotId, starter.player);
  }

  /// A «C» dropped on a starter: its side's armband moves to him.
  void dropArmband(String starterSlotId) {
    final side = starterSlotId.startsWith('H')
        ? ForgedTeam.home
        : ForgedTeam.away;
    setState(() => selectedSlotId = ForgedCard.captainSlotIdOf(side));
    moveArmband(starterSlotId);
  }
}
