import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide_steps.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// How one game plays (artboard `PlayGameSheet`): its world above, and a sheet with the name, how
/// many play it, three steps, and a room with this game already picked.
class GameGuideScreen extends StatelessWidget {
  const GameGuideScreen({required this.gameType, super.key});

  final GameType gameType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guide = describeGameGuide(gameType, l10n);
    final accent = findGameAccentColor(gameType);
    return Scaffold(
      body: Stack(
        children: [
          // Until each game's world is built (screens-plan phase 2), its colour stands in for it.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.55),
                  radius: 0.8,
                  colors: [
                    accent.withValues(alpha: 0.14),
                    NightMatchColors.pitchNight,
                  ],
                ),
              ),
              child: Align(
                alignment: const Alignment(0, -0.55),
                child: Icon(
                  findGameIcon(gameType),
                  size: 120,
                  color: accent.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
              child: Material(
                color: NightMatchColors.raised,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: l10n.playBackToGamesButton,
                  icon: const AppIcon(
                    AppIcons.close,
                    color: NightMatchColors.ink,
                  ),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _GuideSheet(gameType: gameType, guide: guide),
          ),
        ],
      ),
    );
  }
}

class _GuideSheet extends StatelessWidget {
  const _GuideSheet({required this.gameType, required this.guide});

  final GameType gameType;
  final GameGuide guide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.large,
        22,
        MatchSpacing.large,
        MatchSpacing.bottomSafeGap + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MatchRadius.sheet),
        ),
        border: Border(top: BorderSide(color: NightMatchColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(guide.name, style: context.matchText.headline),
              ),
              Pill(
                label: describeGameSeats(
                  findGameSeats(gameType),
                  l10n,
                  isLong: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          Text(
            guide.tagline,
            style: context.matchText.body.copyWith(
              color: NightMatchColors.muted,
            ),
          ),
          const SizedBox(height: MatchSpacing.large),
          GameGuideSteps(steps: guide.steps),
          const SizedBox(height: MatchSpacing.extraLarge),
          AmberButton(
            label: l10n.playWithFriendsButton,
            icon: AppIcons.userPlus,
            onPressed: () => context.push(
              '${PlayPaths.newRoom}?gameType=${convertGameTypeToCode(gameType)}',
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          TextButton(
            onPressed: () => context.pop(),
            style: TextButton.styleFrom(
              foregroundColor: NightMatchColors.muted,
              minimumSize: const Size(0, MatchSizes.touchTarget),
            ),
            child: Text(l10n.playBackToGamesButton),
          ),
        ],
      ),
    );
  }
}
