import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The role card at the start of a round (`ImposterRole`, `ImposterYouAre`): the secret player,
/// or "إنت الإمبوستر". It stays until you tap "تمام" or your clue turn comes.
class ImposterRoleCard extends StatelessWidget {
  const ImposterRoleCard({
    required this.isImposter,
    required this.secretName,
    required this.secondsLeft,
    required this.onReady,
    super.key,
  });

  final bool isImposter;
  final String secretName;

  /// The current clue turn's clock, from the server.
  final int secondsLeft;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isImposter ? NightMatchColors.wrong : NightMatchColors.accent;
    return Semantics(
      liveRegion: true,
      child: Container(
        height: 420,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 22,
          vertical: 28,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.card + 2),
          border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: isImposter ? 0.18 : 0.16),
              blurRadius: 60,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isImposter
                  ? l10n.imposterRoleKickerImposter
                  : l10n.imposterRoleKickerSecret,
              style: context.matchText.caption.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 14),
            Text(
              isImposter ? l10n.imposterRoleTitleImposter : secretName,
              textAlign: TextAlign.center,
              style: context.matchText.headline.copyWith(
                fontSize: 44,
                height: 1.15,
                color: color,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isImposter
                  ? l10n.imposterRoleLineImposter
                  : l10n.imposterRoleLineSecret,
              textAlign: TextAlign.center,
              style: context.matchText.body.copyWith(
                fontSize: 14,
                height: 1.7,
                color: Color.lerp(
                  NightMatchColors.muted,
                  NightMatchColors.ink,
                  0.5,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.imposterRoleHide,
              style: context.matchText.caption.copyWith(fontSize: 12),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onReady,
              style: FilledButton.styleFrom(
                minimumSize: const Size(180, 52),
                backgroundColor: NightMatchColors.accent,
                foregroundColor: NightMatchColors.onAccent,
              ),
              child: Text(
                '${l10n.imposterRoleReady} '
                '0:${secondsLeft.toString().padLeft(2, '0')}',
                style: context.matchText.button.copyWith(
                  color: NightMatchColors.onAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
