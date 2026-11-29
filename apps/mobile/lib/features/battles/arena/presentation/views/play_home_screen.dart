import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/arena_exit_pill.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/lamp_bank.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/play_games_grid.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/random_match_card.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What the center العب button opens (artboard `PlayHomeNext`): the players' tunnel, the random
/// match first, then rooms, then every game on its own world. Full screen, without the tab bar.
class PlayHomeScreen extends StatelessWidget {
  const PlayHomeScreen({super.key});

  static const _tunnelHeight = 844.0;
  static const _fadeFrom = 560.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WorldScaffold(
      world: const ColoredBox(color: NightMatchColors.pitchNight),
      reservesFloodlightBand: false,
      body: SingleChildScrollView(
        child: Stack(
          children: [
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _tunnelHeight,
              child: WorldArt(WorldArts.tunnel),
            ),
            Positioned(
              top: _fadeFrom,
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      WorldArts.tunnel.baseColor.withValues(alpha: 0),
                      WorldArts.tunnel.baseColor,
                    ],
                    stops: const [0, 0.18],
                  ),
                ),
              ),
            ),
            const PositionedDirectional(top: 58, start: 24, child: LampBank()),
            const PositionedDirectional(top: 58, end: 24, child: LampBank()),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                16,
                FloodlightSafeArea.topPaddingOf(context),
                16,
                40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ArenaExitPill.overWorld(
                      label: l10n.playBackButton,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(height: 120),
                  Text(
                    l10n.playTitle,
                    textAlign: TextAlign.center,
                    style: context.matchText.headline.copyWith(
                      fontSize: 46,
                      height: 1.1,
                      shadows: [
                        Shadow(
                          blurRadius: 20,
                          color: NightMatchColors.pitchNight.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  RandomMatchCard(
                    onPlay: () => context.push(PlayPaths.searching),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: l10n.playFriendsRoomButton,
                          onPressed: () => context.push(PlayPaths.newRoom),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SecondaryButton(
                          label: l10n.playHaveCodeButton,
                          onPressed: () => context.push(PlayPaths.joinWithCode),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const PlayGamesGrid(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
