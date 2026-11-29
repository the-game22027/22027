import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// One league of the league sheet (`CompetitionSheet`): crest, name, how many matches, a checkbox.
class CompetitionSheetRow extends StatelessWidget {
  const CompetitionSheetRow({
    required this.competition,
    required this.matchCount,
    required this.isChosen,
    required this.onTap,
    super.key,
  });

  final HubCompetition competition;
  final int matchCount;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.matchText;
    return Semantics(
      checked: isChosen,
      inMutuallyExclusiveGroup: false,
      child: Material(
        color: isChosen
            ? NightMatchColors.amber.withValues(alpha: 0.10)
            : NightMatchColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          side: BorderSide(
            color: isChosen
                ? NightMatchColors.amber.withValues(alpha: 0.6)
                : NightMatchColors.faintLine,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
              child: Row(
                children: [
                  CompetitionCrest(code: competition.code),
                  const SizedBox(width: MatchSpacing.medium),
                  Expanded(
                    child: Text(
                      competition.name,
                      style: text.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '$matchCount',
                    style: text.digits.copyWith(
                      fontSize: 14,
                      color: NightMatchColors.muted,
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.medium),
                  CompetitionCheckbox(isChosen: isChosen),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The competition's code on a disc. The canvas colours each crest with its league's own colour;
/// the app has no league colours, so every disc wears the same token.
class CompetitionCrest extends StatelessWidget {
  const CompetitionCrest({required this.code, this.size = 32, super.key});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: NightMatchColors.raisedHigh,
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(
      dimension: size,
      child: Center(
        child: Text(
          code.length > 3 ? code.substring(0, 3) : code,
          style: context.matchText.digits.copyWith(
            fontSize: size <= 26 ? 9.5 : 11,
            color: NightMatchColors.amber,
          ),
        ),
      ),
    ),
  );
}

class CompetitionCheckbox extends StatelessWidget {
  const CompetitionCheckbox({required this.isChosen, super.key});

  final bool isChosen;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: isChosen ? NightMatchColors.amber : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(
        color: isChosen ? NightMatchColors.amber : NightMatchColors.line,
        width: 2,
      ),
    ),
    child: SizedBox.square(
      dimension: 22,
      child: isChosen
          ? const AppIcon(
              AppIcons.check,
              size: 14,
              color: NightMatchColors.onAmber,
            )
          : null,
    ),
  );
}
