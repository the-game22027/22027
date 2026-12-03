import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The chance to steal (`AuctionSteal`): the headline of who fell where, what to do, and the
/// names already said as chips, which cannot be repeated. [isMine] is you stealing; otherwise
/// it is the rival's steal and only the situation is shown.
class AuctionStealCard extends StatelessWidget {
  const AuctionStealCard({
    required this.isMine,
    required this.headline,
    required this.note,
    required this.secondsLeft,
    required this.rivalName,
    super.key,
  });

  final bool isMine;
  final String headline;
  final String note;
  final int secondsLeft;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = isMine ? NightMatchColors.accent : NightMatchColors.rival;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: accent, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Pill(
                    label: isMine
                        ? l10n.auctionStealChip
                        : l10n.auctionRivalStealing(rivalName),
                    color: isMine
                        ? NightMatchColors.onAccent
                        : NightMatchColors.pitchNight,
                    background: accent,
                  ),
                ),
              ),
              Text(
                '00:${secondsLeft.toString().padLeft(2, '0')}',
                style: context.matchText.digits.copyWith(
                  fontSize: 24,
                  color: secondsLeft <= 3
                      ? NightMatchColors.wrong
                      : NightMatchColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            headline,
            style: context.matchText.headline.copyWith(
              fontSize: 28,
              height: 1.15,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            note,
            style: context.matchText.caption.copyWith(
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// "اتقال قبل كده": the names already said, as chips (orange for the rival's, accent for yours).
class AuctionSaidChips extends StatelessWidget {
  const AuctionSaidChips({required this.title, required this.names, super.key});

  final String title;

  /// (name, isMine) in the order they were said.
  final List<(String, bool)> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.matchText.label.copyWith(fontSize: 13)),
          const SizedBox(height: 10),
          Text(
            l10n.auctionStealSaid,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (name, isMine) in names)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                    border: Border.all(
                      color:
                          (isMine
                                  ? NightMatchColors.accent
                                  : NightMatchColors.rival)
                              .withValues(alpha: 0.40),
                    ),
                  ),
                  child: Text(
                    name,
                    style: context.matchText.label.copyWith(
                      fontSize: 12,
                      color: isMine
                          ? NightMatchColors.accent
                          : NightMatchColors.rival,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
