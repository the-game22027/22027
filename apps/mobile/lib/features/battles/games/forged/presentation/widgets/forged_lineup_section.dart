import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «التشكيلة الأساسية»: a tab per team and its eleven starters as names you can tap.
class ForgedLineupSection extends StatelessWidget {
  const ForgedLineupSection({
    required this.card,
    required this.marks,
    required this.describe,
    required this.shownTeam,
    required this.onShowTeam,
    super.key,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final String Function(ForgedSlotKind kind, String name) describe;
  final ForgedTeam shownTeam;
  final ValueChanged<ForgedTeam> onShowTeam;

  @override
  Widget build(BuildContext context) {
    final heading = context.matchText.caption.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppLocalizations.of(context).forgedStarters, style: heading),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final team in ForgedTeam.values) ...[
              if (team == ForgedTeam.away) const SizedBox(width: 6),
              Expanded(
                child: _TeamTab(
                  name: team == ForgedTeam.home
                      ? card.home.name
                      : card.away.name,
                  isSelected: team == shownTeam,
                  onTap: () => onShowTeam(team),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final starter in card.lineupOf(shownTeam).starters)
              ?marks.chipOf(card, starter.slotId, describe: describe),
          ],
        ),
      ],
    );
  }
}

class _TeamTab extends StatelessWidget {
  const _TeamTab({
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: isSelected ? NightMatchColors.raisedHigh : null,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? NightMatchColors.chalk.withValues(alpha: .30)
              : NightMatchColors.faintLine,
        ),
      ),
      child: PressableSurface(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.label.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? NightMatchColors.ink : NightMatchColors.muted,
            ),
          ),
        ),
      ),
    ),
  );
}
