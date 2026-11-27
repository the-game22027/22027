import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_tile.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/random_match_card.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What the center العب button opens (artboard `PlayHome`): the random match first, then rooms,
/// then every game to learn. Full screen, without the tab bar.
class PlayHomeScreen extends StatelessWidget {
  const PlayHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: PitchWorld(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              MatchSpacing.small,
              MatchSpacing.screenGutter,
              MatchSpacing.huge,
            ),
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _ExitButton(label: l10n.playExit),
              ),
              const SizedBox(height: MatchSpacing.large),
              Text(
                l10n.playTitle,
                style: context.matchText.headline.copyWith(fontSize: 44),
              ),
              const SizedBox(height: MatchSpacing.large),
              RandomMatchCard(onPlay: () => context.push(PlayPaths.searching)),
              const SizedBox(height: MatchSpacing.medium),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.playFriendsRoomButton,
                      icon: Icons.group_add_outlined,
                      onPressed: () => context.push(PlayPaths.newRoom),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.playHaveCodeButton,
                      icon: Icons.dialpad_rounded,
                      onPressed: () => context.push(PlayPaths.joinWithCode),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MatchSpacing.huge),
              _GamesHeading(
                title: l10n.playGamesTitle,
                hint: l10n.playGamesHint,
              ),
              const SizedBox(height: MatchSpacing.medium),
              for (var index = 0; index < playableGameTypes.length; index += 2)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 10),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final gameType
                            in playableGameTypes.skip(index).take(2)) ...[
                          if (gameType != playableGameTypes[index])
                            const SizedBox(width: 10),
                          Expanded(
                            child: GameTile(
                              gameType: gameType,
                              onTap: () =>
                                  context.push(PlayPaths.gameGuide(gameType)),
                            ),
                          ),
                        ],
                        if (index + 1 >= playableGameTypes.length)
                          const Expanded(child: SizedBox()),
                      ],
                    ),
                  ),
                ),
              Text(
                l10n.playImposterRoomsOnly,
                style: context.matchText.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExitButton extends StatelessWidget {
  const _ExitButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => context.pop(),
    style: TextButton.styleFrom(
      backgroundColor: NightMatchColors.raised,
      foregroundColor: NightMatchColors.ink,
      minimumSize: const Size(0, MatchSizes.touchTarget),
      shape: const StadiumBorder(),
    ),
    icon: Icon(
      Directionality.of(context) == TextDirection.rtl
          ? Icons.chevron_right
          : Icons.chevron_left,
      size: 18,
    ),
    label: Text(
      label,
      style: context.matchText.label.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class _GamesHeading extends StatelessWidget {
  const _GamesHeading({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(title, style: context.matchText.title),
      const SizedBox(width: MatchSpacing.medium),
      Expanded(
        child: Text(
          hint,
          style: context.matchText.caption,
          textAlign: TextAlign.end,
        ),
      ),
    ],
  );
}
