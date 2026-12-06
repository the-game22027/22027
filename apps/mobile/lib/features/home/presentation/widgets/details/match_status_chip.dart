import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The one status chip under the hero: the countdown before kickoff, "kicked off" while no update
/// has come, the live minute, full time, or postponed / called off.
class MatchStatusChip extends StatelessWidget {
  const MatchStatusChip({
    required this.details,
    required this.phase,
    super.key,
  });

  final HubMatchDetailsBundle details;
  final PredictionPhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = details.match;
    return switch (phase) {
      PredictionPhase.open => Pill(
        label:
            formatKickoffCountdown(match.kickoffAt, details.serverTime, l10n) ??
            l10n.matchDetailsLocksAtKickoff,
        color: NightMatchColors.accent,
        background: NightMatchColors.accent.withValues(alpha: 0.14),
      ),
      PredictionPhase.locked => Pill(label: l10n.matchDetailsKickedOffPill),
      PredictionPhase.live => Pill(
        label: details.liveMinute == null
            ? l10n.matchDetailsLiveNoMinute
            : l10n.matchDetailsLivePill(details.liveMinute!),
        color: NightMatchColors.wrong,
        background: NightMatchColors.wrong.withValues(alpha: 0.14),
        dotColor: NightMatchColors.wrong,
      ),
      PredictionPhase.finished => Pill(label: l10n.matchDetailsEndedPill),
      PredictionPhase.postponed || PredictionPhase.calledOff => Pill(
        label: formatMatchDetailsStatus(match, l10n),
        color: NightMatchColors.yellowCard,
        background: NightMatchColors.yellowCard.withValues(alpha: 0.12),
      ),
    };
  }
}
