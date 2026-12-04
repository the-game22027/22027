import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// One league of the league sheet (`CompetitionSheet`) as a compact tile: crest, name and how many
/// matches. A chosen league is outlined and filled in accent; there is no checkbox, so two tiles fit
/// side by side and the sheet stays short (PO, 2026-11-30).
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
            ? NightMatchColors.accent.withValues(alpha: 0.12)
            : NightMatchColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          side: BorderSide(
            color: isChosen
                ? NightMatchColors.accent
                : NightMatchColors.faintLine,
            width: isChosen ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MatchRadius.medium),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              child: Row(
                children: [
                  CompetitionCrest(
                    code: competition.code,
                    emblemUrl: competition.emblemUrl,
                    size: 28,
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Expanded(
                    child: Text(
                      competition.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.body.copyWith(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: isChosen
                            ? NightMatchColors.accent
                            : NightMatchColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small - 2),
                  Text(
                    '$matchCount',
                    style: text.digits.copyWith(
                      fontSize: 12,
                      color: NightMatchColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The league emblem from the server, or its code on a disc while there is none.
class CompetitionCrest extends StatelessWidget {
  const CompetitionCrest({
    required this.code,
    this.emblemUrl,
    this.size = 32,
    super.key,
  });

  final String code;
  final String? emblemUrl;
  final double size;

  @override
  Widget build(BuildContext context) => NetworkCrest(
    code: code,
    imageUrl: emblemUrl,
    size: size,
    codeStyle: context.matchText.digits.copyWith(
      fontSize: size <= 26 ? 9.5 : 11,
      color: NightMatchColors.accent,
    ),
  );
}
