import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "الرالي لحد دلوقتي" in `OneTwoPlay`: the last 3 returns, newest first, then the seed.
class OneTwoRecentChain extends StatelessWidget {
  const OneTwoRecentChain({
    required this.round,
    required this.youId,
    required this.rivalName,
    super.key,
  });

  final OneTwoRound round;
  final String youId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recent = round.chain.reversed.take(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          round.chain.isEmpty ? l10n.oneTwoChainFirst : l10n.oneTwoChainTitle,
          style: context.matchText.caption.copyWith(fontSize: 12),
        ),
        for (final link in recent)
          _ChainRow(
            name: link.entity.name,
            how:
                '${describePassChip(link.passType, l10n)} · '
                '${link.returnedBy == youId ? l10n.oneTwoYou : rivalName}',
            color: link.returnedBy == youId
                ? NightMatchColors.accent
                : NightMatchColors.rival,
          ),
        _ChainRow(
          name: round.seed.name,
          how: l10n.oneTwoSeedTag,
          color: NightMatchColors.muted,
        ),
      ],
    );
  }
}

class _ChainRow extends StatelessWidget {
  const _ChainRow({required this.name, required this.how, required this.color});

  final String name;
  final String how;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: 34,
    margin: const EdgeInsetsDirectional.only(top: MatchSpacing.tiny),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: NightMatchColors.card.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(MatchRadius.small),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
        const SizedBox(width: MatchSpacing.small),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.label.copyWith(fontSize: 13),
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Text(how, style: context.matchText.caption.copyWith(fontSize: 11)),
      ],
    ),
  );
}
