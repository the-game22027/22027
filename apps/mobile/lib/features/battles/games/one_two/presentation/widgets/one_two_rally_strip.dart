import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';

/// The rally so far on one line: the seed, then every returned name, a dot in the colour of who
/// returned it. The newest name is on the end side and stays in view; older ones scroll away.
class OneTwoRallyStrip extends StatelessWidget {
  const OneTwoRallyStrip({required this.round, required this.youId, super.key});

  final OneTwoRound round;
  final String youId;

  @override
  Widget build(BuildContext context) {
    final names = [
      (round.seed.name, NightMatchColors.muted),
      for (final link in round.chain)
        (
          link.entity.name,
          link.returnedBy == youId
              ? NightMatchColors.accent
              : NightMatchColors.rival,
        ),
    ];
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        // Built from the newest, so the latest name is always on screen.
        reverse: true,
        itemCount: names.length,
        separatorBuilder: (context, _) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Center(
            child: AppIcon(
              AppIcons.arrowEndSmall,
              size: 12,
              color: NightMatchColors.disabled,
            ),
          ),
        ),
        itemBuilder: (context, index) {
          final (name, color) = names[names.length - 1 - index];
          return _NameChip(name: name, color: color);
        },
      ),
    );
  }
}

class _NameChip extends StatelessWidget {
  const _NameChip({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: NightMatchColors.card.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 7),
        ),
        const SizedBox(width: MatchSpacing.small),
        Text(name, style: context.matchText.label.copyWith(fontSize: 12.5)),
      ],
    ),
  );
}
