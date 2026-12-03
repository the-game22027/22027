import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_guide_dialog_parts.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Opens how a game plays in the middle of the screen, one step at a time like the onboarding.
/// A tap outside, the close button or the last button dismisses it (PO, 2026-11-29).
Future<void> showGameGuideDialog(BuildContext context, GameType gameType) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.of(context).gameGuideCloseLabel,
      barrierColor: NightMatchColors.pitchNight.withValues(alpha: 0.78),
      transitionDuration: const Duration(milliseconds: 220),
      transitionBuilder: (context, animation, _, child) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(
            begin: 0.94,
            end: 1.0,
          ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
          child: child,
        ),
      ),
      pageBuilder: (context, _, _) =>
          Center(child: _GameGuideCard(gameType: gameType)),
    );

class _GameGuideCard extends StatefulWidget {
  const _GameGuideCard({required this.gameType});

  final GameType gameType;

  @override
  State<_GameGuideCard> createState() => _GameGuideCardState();
}

class _GameGuideCardState extends State<_GameGuideCard> {
  final _pages = PageController();
  var _step = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guide = describeGameGuide(widget.gameType, l10n);
    final accent = findGameAccentColor(widget.gameType);
    final isLast = _step == guide.steps.length - 1;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: 330,
        margin: const EdgeInsets.all(MatchSpacing.large),
        padding: const EdgeInsets.all(MatchSpacing.extraLarge),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.sheet),
          border: Border.all(color: NightMatchColors.line),
          boxShadow: [
            BoxShadow(color: accent.withValues(alpha: 0.18), blurRadius: 48),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GameGuideBadge(gameType: widget.gameType, accent: accent),
                const SizedBox(width: MatchSpacing.medium),
                Expanded(
                  child: Text(guide.name, style: context.matchText.headline),
                ),
                IconButton(
                  tooltip: l10n.gameGuideCloseLabel,
                  icon: const AppIcon(AppIcons.close, size: 20),
                  color: NightMatchColors.muted,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: MatchSpacing.large),
            SizedBox(
              height: 150,
              child: PageView(
                controller: _pages,
                onPageChanged: (step) => setState(() => _step = step),
                children: [
                  for (final (index, step) in guide.steps.indexed)
                    GameGuideStepPage(
                      number: index + 1,
                      text: step,
                      accent: accent,
                    ),
                ],
              ),
            ),
            const SizedBox(height: MatchSpacing.medium),
            GameGuideDots(
              count: guide.steps.length,
              active: _step,
              accent: accent,
            ),
            const SizedBox(height: MatchSpacing.large),
            AccentButton(
              label: isLast
                  ? l10n.gameGuideDoneButton
                  : l10n.onboardingNextButton,
              onPressed: isLast
                  ? () => Navigator.of(context).pop()
                  : () => _pages.nextPage(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
