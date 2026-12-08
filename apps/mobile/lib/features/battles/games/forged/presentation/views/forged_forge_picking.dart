import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/actions/forged_actions.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_forge_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';

/// What you pick while you forge and what it sends: a name to type, a bench player and the
/// starter he replaces, or the captain's armband and the starter who takes it (`08` §26.3).
mixin ForgedForgePicking on State<ForgedForgeView> {
  String? selectedSlotId;
  ForgedBenchPlayer? benchPick;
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
      if (error == null) {
        selectedSlotId = null;
        benchPick = null;
      }
    });
  }

  void swapFromBench(String slotId, ForgedBenchPlayer bench) =>
      settleForge(widget.actions.forgePlayer(slotId, bench.player), slotId);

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
    settleForge(
      widget.actions.forgePlayer(captainSlotId, starter.player),
      captainSlotId,
    );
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
