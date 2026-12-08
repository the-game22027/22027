import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The strip under the bar (`ImposterPlay`): the secret player, or "إنت · الإمبوستر" for the
/// imposter, and the server's clock of the current phase.
class ImposterSecretStrip extends StatelessWidget {
  const ImposterSecretStrip({
    required this.isImposter,
    required this.secretName,
    required this.secondsLeft,
    super.key,
  });

  final bool isImposter;
  final String secretName;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isImposter ? NightMatchColors.wrong : NightMatchColors.accent;
    return Container(
      height: 46,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: color.withValues(alpha: isImposter ? 0.45 : 0.35),
        ),
      ),
      child: Row(
        children: [
          Text(
            isImposter ? l10n.imposterYouLabel : l10n.imposterSecretLabel,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isImposter ? l10n.imposterSecretImposter : secretName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.label.copyWith(
                fontSize: 15,
                color: color,
              ),
            ),
          ),
          Text(
            '0:${secondsLeft.toString().padLeft(2, '0')}',
            style: context.matchText.digits.copyWith(
              fontSize: 18,
              color: secondsLeft <= 5
                  ? NightMatchColors.wrong
                  : NightMatchColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
