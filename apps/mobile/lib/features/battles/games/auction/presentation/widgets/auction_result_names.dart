import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_reveal.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "كشف القائمة كاملة" in `AuctionResult`: every name of the list in two columns, marked with
/// who said it; the ones nobody said are the "how did I forget him!" moment.
class AuctionResultNames extends StatelessWidget {
  const AuctionResultNames({
    required this.title,
    required this.reveal,
    required this.youId,
    required this.rivalName,
    super.key,
  });

  final String title;
  final AuctionReveal reveal;
  final String youId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isStolen = reveal.end == AuctionRoundEnd.stolen;
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.matchText.label.copyWith(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: MatchSpacing.small),
              Pill(
                label: l10n.auctionListCount(reveal.names.length),
                color: NightMatchColors.accent,
                background: NightMatchColors.card,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.auctionRevealTitle,
            style: context.matchText.caption.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) {
              final width = (box.maxWidth - 6) / 2;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final name in reveal.names)
                    SizedBox(
                      width: width,
                      child: _NameTile(
                        name: name.player.name,
                        saidBy: name.saidBy,
                        youId: youId,
                        rivalName: rivalName,
                        isStolenByYou:
                            isStolen &&
                            name.saidBy == youId &&
                            reveal.winnerIds.contains(youId),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NameTile extends StatelessWidget {
  const _NameTile({
    required this.name,
    required this.saidBy,
    required this.youId,
    required this.rivalName,
    required this.isStolenByYou,
  });

  final String name;
  final String? saidBy;
  final String youId;
  final String rivalName;
  final bool isStolenByYou;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMine = saidBy == youId;
    final said = saidBy != null;
    final color = isMine ? NightMatchColors.accent : NightMatchColors.rival;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: MatchSpacing.small,
      ),
      decoration: BoxDecoration(
        color: !said
            ? null
            : isMine
            ? NightMatchColors.raisedHigh
            : NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.small + 2),
        border: Border.all(
          color: !said
              ? NightMatchColors.chalk.withValues(alpha: 0.18)
              : color.withValues(alpha: isMine ? 0.55 : 0.40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: context.matchText.label.copyWith(
              fontSize: 12.5,
              color: said ? NightMatchColors.ink : NightMatchColors.muted,
            ),
          ),
          Text(
            !said
                ? l10n.auctionTagNobody
                : isStolenByYou
                ? l10n.auctionTagYouStole
                : isMine
                ? l10n.auctionTagYou
                : rivalName,
            style: context.matchText.caption.copyWith(
              fontSize: 10.5,
              color: said ? color : NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
