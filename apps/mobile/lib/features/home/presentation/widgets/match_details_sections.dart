import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Scoreboard card at the top of `Details.dc.html`.
class MatchScoreboardCard extends StatelessWidget {
  const MatchScoreboardCard({required this.match, super.key});

  final HubMatch match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final homeScore = match.score == null ? '–' : '${match.score!.home}';
    final awayScore = match.score == null ? '–' : '${match.score!.away}';
    return SolidCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: 18,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: _DetailTeamBadge(team: match.homeTeam)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    homeScore,
                    style: context.matchText.digits.copyWith(
                      fontSize: 56,
                      height: 1,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: MatchSpacing.medium,
                    ),
                    child: Text(
                      '-',
                      style: context.matchText.digits.copyWith(
                        fontSize: 36,
                        color: NightMatchColors.muted.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                  Text(
                    awayScore,
                    style: context.matchText.digits.copyWith(
                      fontSize: 56,
                      height: 1,
                    ),
                  ),
                ],
              ),
              Flexible(child: _DetailTeamBadge(team: match.awayTeam)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatMatchDetailsStatus(match, l10n),
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTeamBadge extends StatelessWidget {
  const _DetailTeamBadge({required this.team});

  final HubTeam team;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 96,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 2),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: NightMatchColors.raisedHigh,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              team.badgeCode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.caption.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            team.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.matchText.label.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Own prediction summary card on `Details.dc.html`.
class OwnPredictionCard extends StatelessWidget {
  const OwnPredictionCard({required this.match, this.ownPrediction, super.key});

  final HubMatch match;
  final HubOwnPrediction? ownPrediction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pred = ownPrediction;
    final headline = pred == null
        ? l10n.predictionsNoPickYet
        : l10n.predictionsYourPickLabel(
            formatNamedScorePick(
              homeName: match.homeTeam.name,
              awayName: match.awayTeam.name,
              homeGoals: pred.homeGoals,
              awayGoals: pred.awayGoals,
              l10n: l10n,
            ),
          );
    final points = pred?.points;
    return SolidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  headline,
                  style: context.matchText.title.copyWith(fontSize: 18),
                ),
              ),
              if (points != null) ...[
                const SizedBox(width: MatchSpacing.small),
                Pill(
                  label: points > 0
                      ? l10n.predictionsPointsEarnedPill(points)
                      : '0',
                  background: points > 0
                      ? NightMatchColors.accent
                      : NightMatchColors.raised,
                  color: points > 0
                      ? NightMatchColors.onAccent
                      : NightMatchColors.muted,
                ),
              ],
            ],
          ),
          if (pred?.explanation case final explanation?) ...[
            const SizedBox(height: MatchSpacing.small),
            Text(
              explanation,
              style: context.matchText.body.copyWith(
                fontSize: 14,
                height: 1.6,
                color: NightMatchColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
