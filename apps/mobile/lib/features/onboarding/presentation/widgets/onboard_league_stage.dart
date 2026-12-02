import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/onboarding/domain/models/onboarding_models.dart';
import 'package:the_game/features/onboarding/presentation/widgets/onboard_league_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Interactive squad ranking card and monthly prize pill on `OnboardLeague`.
class OnboardLeagueStage extends StatelessWidget {
  const OnboardLeagueStage({
    required this.selectedPeriod,
    required this.onPeriodSelected,
    super.key,
  });

  final OnboardingDemoPeriod selectedPeriod;
  final ValueChanged<OnboardingDemoPeriod> onPeriodSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = _rowsForPeriod(selectedPeriod, l10n);
    final periods = [
      (OnboardingDemoPeriod.week, l10n.onboardingLeaguePeriodWeek),
      (OnboardingDemoPeriod.month, l10n.onboardingLeaguePeriodMonth),
      (OnboardingDemoPeriod.all, l10n.onboardingLeaguePeriodAll),
    ];
    return Column(
      children: [
        SolidCard(
          padding: const EdgeInsetsDirectional.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.onboardingLeagueName,
                      style: context.matchText.label.copyWith(fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.raised,
                      borderRadius: BorderRadius.circular(MatchRadius.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (period, label) in periods)
                            OnboardPeriodTab(
                              label: label,
                              isSelected: period == selectedPeriod,
                              onTap: () => onPeriodSelected(period),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var index = 0; index < rows.length; index++) ...[
                if (index > 0) const SizedBox(height: 6),
                OnboardLeagueRow(rank: index + 1, entry: rows[index]),
              ],
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.large),
        DecoratedBox(
          decoration: BoxDecoration(
            color: NightMatchColors.accent,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 16,
                  color: NightMatchColors.onAccent,
                ),
                const SizedBox(width: MatchSpacing.small),
                Text(
                  l10n.onboardingLeaguePrizePill,
                  style: context.matchText.label.copyWith(
                    fontSize: 13,
                    color: NightMatchColors.onAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<({String name, String points, bool isMe})> _rowsForPeriod(
    OnboardingDemoPeriod period,
    AppLocalizations l10n,
  ) => switch (period) {
    OnboardingDemoPeriod.week => [
      (name: l10n.onboardingLeaguePlayerKarim, points: '48', isMe: false),
      (name: l10n.onboardingYouLabel, points: '41', isMe: true),
      (name: l10n.onboardingLeaguePlayerOmar, points: '33', isMe: false),
      (name: l10n.onboardingLeaguePlayerYoussef, points: '20', isMe: false),
    ],
    OnboardingDemoPeriod.month => [
      (name: l10n.onboardingYouLabel, points: '186', isMe: true),
      (name: l10n.onboardingLeaguePlayerKarim, points: '171', isMe: false),
      (name: l10n.onboardingLeaguePlayerOmar, points: '140', isMe: false),
      (name: l10n.onboardingLeaguePlayerYoussef, points: '97', isMe: false),
    ],
    OnboardingDemoPeriod.all => [
      (name: l10n.onboardingLeaguePlayerOmar, points: '1,204', isMe: false),
      (name: l10n.onboardingYouLabel, points: '1,180', isMe: true),
      (name: l10n.onboardingLeaguePlayerKarim, points: '1,066', isMe: false),
      (name: l10n.onboardingLeaguePlayerYoussef, points: '742', isMe: false),
    ],
  };
}
