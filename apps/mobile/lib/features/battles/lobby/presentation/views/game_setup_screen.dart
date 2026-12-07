import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/design/components/back_icon_button.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/game_setup_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_choices.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_hero.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_levels.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_rounds_card.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_steps.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_topic_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What a game card opens (artboard `GameSetupNext`): the game's scene in the background, its name, three facts,
/// how it plays, then the rounds, topics and level to customize before a room with just this game
/// is made.
class GameSetupScreen extends ConsumerWidget {
  const GameSetupScreen({
    required this.gameType,
    this.initialInviteUserIds = const [],
    super.key,
  });

  final GameType gameType;
  final List<String> initialInviteUserIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = gameSetupViewModelProvider(gameType);
    final setup = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    ref
      ..listen(provider.select((state) => state.isCreated), (_, isCreated) {
        if (isCreated) context.pushReplacement(PlayPaths.lobby);
      })
      ..listen(provider.select((state) => state.errorCode), (_, code) {
        if (code != null) TopNotice.show(context, _errorText(l10n, code));
      });
    final guide = describeGameGuide(gameType, l10n);
    final limits = setup.limits;
    final minutes = (limits.officialRounds * limits.secondsPerRound / 60)
        .round();
    return WorldScaffold(
      world: GameSetupBackdrop(gameType: gameType),
      reservesFloodlightBand: false,
      body: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MediaQuery.paddingOf(context).top + MatchSpacing.medium,
          MatchSpacing.screenGutter,
          MatchSpacing.bottomSafeGap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Back · the scene in the world behind · name · facts · how it plays · the choices.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BackIconButton(onPressed: () => context.pop()),
            ),
            // The scene is in the world behind; the page leaves it room.
            const SizedBox(height: GameSetupBackdrop.sceneHeight - 8),
            GameSetupIdentity(
              gameType: gameType,
              name: guide.name,
              tagline: guide.tagline,
            ),
            const SizedBox(height: MatchSpacing.large),
            GameSetupFacts(
              gameType: gameType,
              facts: [
                (
                  describeGameSeats(findGameSeats(gameType), l10n),
                  l10n.gameSetupFactPlayers,
                ),
                ('${limits.officialRounds}', l10n.gameSetupFactRounds),
                (
                  l10n.gameSetupMatchMinutes(minutes < 1 ? 1 : minutes),
                  l10n.gameSetupFactMatch,
                ),
              ],
            ),
            const SizedBox(height: MatchSpacing.large),
            GameSetupTitle(l10n.gameSetupHowToPlayButton),
            const SizedBox(height: MatchSpacing.small),
            GameSetupSteps(gameType: gameType, steps: guide.steps),
            const SizedBox(height: MatchSpacing.large),
            GameSetupRoundsCard(
              rounds: setup.rounds,
              officialRounds: setup.limits.officialRounds,
              maxRounds: setup.limits.maxRounds,
              onChange: viewModel.changeRounds,
            ),
            if (setup.topics.isNotEmpty) ...[
              const SizedBox(height: MatchSpacing.large),
              GameSetupTitle(l10n.gameSetupTopicsTitle),
              const SizedBox(height: MatchSpacing.small),
              RoomTopicRow(
                topics: setup.topics,
                pickedSlugs: setup.pickedTopicSlugs,
                onPickGeneral: viewModel.pickEveryTopic,
                onToggle: viewModel.toggleTopic,
              ),
            ],
            const SizedBox(height: MatchSpacing.large),
            GameSetupTitle(l10n.gameSetupLevelTitle),
            const SizedBox(height: MatchSpacing.small),
            GameSetupLevelTiles(setup: setup, onPick: viewModel.pickLevel),
            const SizedBox(height: MatchSpacing.small),
            Text(
              l10n.gameSetupLevelNote,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
            const SizedBox(height: MatchSpacing.large),
            AccentButton(
              label: l10n.gameSetupCreateButton,
              isBusy: setup.isSaving,
              onPressed: () => viewModel.createRoomWithThisGame(
                inviteUserIds: initialInviteUserIds,
              ),
            ),
            const SizedBox(height: MatchSpacing.medium),
            Text(
              l10n.gameSetupFootnote,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
            if (ref.watch(appConfigProvider).isDevFlavor &&
                findGameSeats(gameType) != GameSeats.threeOrMore &&
                findGameSeats(gameType) != GameSeats.fourOrMore) ...[
              const SizedBox(height: MatchSpacing.large),
              SecondaryButton(
                label: l10n.gameSetupTryWithBotButton,
                onPressed: () => context.push(PlayPaths.searchingFor(gameType)),
              ),
              const SizedBox(height: MatchSpacing.small),
              Text(
                l10n.gameSetupTryWithBotNote,
                textAlign: TextAlign.center,
                style: context.matchText.caption.copyWith(
                  color: NightMatchColors.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'PLAYER_BUSY' => l10n.errorConflict,
    'GAME_PLAYS_ALONE' => l10n.roomErrorGamePlaysAlone,
    'NOT_ENOUGH_CONTENT' || 'INVALID_SEGMENTS' => l10n.roomErrorInvalidSegments,
    _ => l10n.errorUnexpected,
  };
}
