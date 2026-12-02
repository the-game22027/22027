import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A friend who can be read with «قريتك»: their id and the name on the chip.
class ExclusiveReadTarget {
  const ExclusiveReadTarget({required this.participantId, required this.name});

  final String participantId;
  final String name;
}

/// The kind of the third box (artboard `ExclusiveWrite`): «اسم», or «قريتك» on one friend. The
/// read chips are off once a read is used or the boxes are full.
class ExclusiveReadChips extends StatelessWidget {
  const ExclusiveReadChips({
    required this.targets,
    required this.selectedTargetId,
    required this.canRead,
    required this.onSelectName,
    required this.onSelectTarget,
    super.key,
  });

  final List<ExclusiveReadTarget> targets;

  /// The friend being read, or null while writing a name.
  final String? selectedTargetId;
  final bool canRead;
  final VoidCallback onSelectName;
  final ValueChanged<String> onSelectTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _Chip(
          label: l10n.exclusiveChipName,
          isSelected: selectedTargetId == null,
          selectedColor: NightMatchColors.accent,
          onSelectedColor: NightMatchColors.onAccent,
          onTap: onSelectName,
        ),
        for (final target in targets)
          _Chip(
            label: l10n.exclusiveChipRead(target.name),
            isSelected: selectedTargetId == target.participantId,
            isEnabled: canRead,
            selectedColor: NightMatchColors.rival,
            onSelectedColor: NightMatchColors.pitchNight,
            onTap: () => onSelectTarget(target.participantId),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.onSelectedColor,
    required this.onTap,
    this.isEnabled = true,
  });

  final String label;
  final bool isSelected;
  final bool isEnabled;
  final Color selectedColor;
  final Color onSelectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: isEnabled || isSelected ? 1 : 0.4,
    child: GestureDetector(
      onTap: isEnabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 34,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : NightMatchColors.raised,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? selectedColor : NightMatchColors.line,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: context.matchText.label.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isSelected ? onSelectedColor : NightMatchColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
