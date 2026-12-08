import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_name_chip.dart';

/// How a card is shown in a phase: the slot being typed for, names shown instead of the card's
/// (your own lie, or the lie at the reveal), the struck-through lie with its truth, the slot you
/// accused, the part the lens points at, and which names can be tapped.
class ForgedCardMarks {
  const ForgedCardMarks({
    this.selectedSlotId,
    this.shownNames = const {},
    this.forgedSlotId,
    this.forgedTruth,
    this.ringSlotId,
    this.focusPart,
    this.tappableSlotIds,
    this.onTapSlot,
    this.benchSwap,
  });

  final String? selectedSlotId;

  /// Names shown on these slots instead of the card's.
  final Map<String, EntityRef> shownNames;

  /// At the reveal: the lie, struck through, with [forgedTruth] beside it.
  final String? forgedSlotId;
  final EntityRef? forgedTruth;
  final String? ringSlotId;

  /// The lens's part: the other parts are dimmed.
  final ForgedPart? focusPart;

  /// Null: every name can be tapped while [onTapSlot] is set.
  final Set<String>? tappableSlotIds;
  final ValueChanged<String>? onTapSlot;

  /// Set while you forge: the bench can be dragged onto a starter of the same line.
  final ForgedBenchSwap? benchSwap;

  EntityRef? nameOn(ForgedCard card, String slotId) =>
      shownNames[slotId] ?? card.findNameOfSlot(slotId);

  double opacityOf(ForgedPart part) =>
      focusPart == null ||
          focusPart == ForgedPart.clean ||
          focusPart == ForgedPart.unknown ||
          focusPart == part
      ? 1
      : .28;

  ForgedChipLook lookOf(String slotId) => slotId == forgedSlotId
      ? ForgedChipLook.forged
      : slotId == selectedSlotId
      ? ForgedChipLook.selected
      : ForgedChipLook.plain;

  VoidCallback? tapOf(String slotId) {
    final onTap = onTapSlot;
    if (onTap == null) return null;
    if (tappableSlotIds != null && !tappableSlotIds!.contains(slotId)) {
      return null;
    }
    return () => onTap(slotId);
  }

  /// The chip of [slotId] on [card], or nothing for an empty slot.
  Widget? chipOf(
    ForgedCard card,
    String slotId, {
    required String Function(ForgedSlotKind kind, String name) describe,
    double fontSize = 15,
    bool isCompact = false,
    bool isPlain = false,
    bool isOneLine = false,
    Color plainColor = NightMatchColors.ink,
  }) {
    final name = nameOn(card, slotId)?.name;
    if (name == null) return null;
    return ForgedNameChip(
      name: name,
      semanticLabel: describe(findForgedSlotKind(slotId), name),
      look: lookOf(slotId),
      truth: slotId == forgedSlotId ? forgedTruth?.name : null,
      hasRing: slotId == ringSlotId,
      fontSize: fontSize,
      isCompact: isCompact,
      isPlain: isPlain,
      isOneLine: isOneLine,
      plainColor: plainColor,
      onTap: tapOf(slotId),
    );
  }
}
