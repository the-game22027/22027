import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Sample unsaid safe answers shown after a round (`RoundEnded.reveal`).
class MinesSamplesCard extends StatelessWidget {
  const MinesSamplesCard({required this.samples, super.key});

  final List<String> samples;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.chalk.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.minesResultSamplesTitle(samples.length),
            style: context.matchText.caption.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final sample in samples)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                    border: Border.all(
                      color: NightMatchColors.chalk.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Text(
                      sample,
                      style: context.matchText.caption.copyWith(
                        color: NightMatchColors.ink,
                      ),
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
