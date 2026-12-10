import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_draft.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Short, normal or long: half, the official or double rounds for every game at once.
class RoomLengthPicker extends StatelessWidget {
  const RoomLengthPicker({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final RoomLength selected;
  final ValueChanged<RoomLength> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = [
      (RoomLength.short, l10n.roomLengthShort, l10n.roomLengthShortHint),
      (RoomLength.normal, l10n.roomLengthNormal, l10n.roomLengthNormalHint),
      (RoomLength.long, l10n.roomLengthLong, l10n.roomLengthLongHint),
    ];
    return Row(
      children: [
        for (final (index, (length, name, hint)) in options.indexed) ...[
          if (index > 0) const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Semantics(
              button: true,
              selected: length == selected,
              child: PressableBox(
                onTap: () => onSelected(length),
                constraints: const BoxConstraints(minHeight: 48),
                decoration: BoxDecoration(
                  color: length == selected
                      ? NightMatchColors.accent.withValues(alpha: 0.14)
                      : NightMatchColors.card,
                  borderRadius: BorderRadius.circular(MatchRadius.medium),
                  border: Border.all(
                    color: length == selected
                        ? NightMatchColors.accent
                        : NightMatchColors.faintLine,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: context.matchText.label.copyWith(
                        color: length == selected
                            ? NightMatchColors.accent
                            : NightMatchColors.ink,
                      ),
                    ),
                    Text(
                      hint,
                      style: context.matchText.caption.copyWith(
                        color: NightMatchColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
