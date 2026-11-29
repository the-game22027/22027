import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/living_game_world.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/arena_exit_pill.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card_world.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_guide_dialog.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/lamp_bank.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/game_setup_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_choices.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_levels.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/game_setup_rounds_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What a game card opens (artboard `GameSetup`): the game's own world, its name, and the rounds,
/// topics and level to customize before a room with just this game is made.
class GameSetupScreen extends ConsumerWidget {
  const GameSetupScreen({required this.gameType, super.key});

  final GameType gameType;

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
    final accent = findGameAccentColor(gameType);
    final world = findWorldOfGame(gameType);
    return WorldScaffold(
      world: LivingGameWorld(
        art: world,
        accent: accent,
        artLift: world == WorldArts.tacticsBoard ? 4 : 1.8,
      ),
      reservesFloodlightBand: false,
      body: Stack(
        children: [
          const PositionedDirectional(top: 58, start: 24, child: LampBank()),
          const PositionedDirectional(top: 58, end: 24, child: LampBank()),
          SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              FloodlightSafeArea.topPaddingOf(context),
              MatchSpacing.screenGutter,
              MatchSpacing.bottomSafeGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ArenaExitPill.overWorldBack(
                      label: l10n.playBackButton,
                      onPressed: () => context.pop(),
                    ),
                    _HowToPlayPill(
                      label: l10n.gameSetupHowToPlayButton,
                      onPressed: () => showGameGuideDialog(context, gameType),
                    ),
                  ],
                ),
                const SizedBox(height: 84),
                Text(guide.name, style: context.matchText.pageTitle),
                const SizedBox(height: MatchSpacing.tiny),
                Text(
                  '${guide.tagline} · ${describeGameSeats(findGameSeats(gameType), l10n, isLong: true)}',
                  style: context.matchText.body.copyWith(
                    color: NightMatchColors.muted,
                  ),
                ),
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
                  GameSetupTopicChips(
                    setup: setup,
                    onPickEvery: viewModel.pickEveryTopic,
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
                AmberButton(
                  label: l10n.gameSetupCreateButton,
                  isBusy: setup.isSaving,
                  onPressed: viewModel.createRoomWithThisGame,
                ),
                const SizedBox(height: MatchSpacing.medium),
                Text(
                  l10n.gameSetupFootnote,
                  textAlign: TextAlign.center,
                  style: context.matchText.caption.copyWith(
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'PLAYER_BUSY' => l10n.errorConflict,
    'NOT_ENOUGH_CONTENT' || 'INVALID_SEGMENTS' => l10n.roomErrorInvalidSegments,
    _ => l10n.errorUnexpected,
  };
}

class _HowToPlayPill extends StatelessWidget {
  const _HowToPlayPill({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: NightMatchColors.pitchNight.withValues(alpha: 0.72),
    shape: const StadiumBorder(side: BorderSide(color: NightMatchColors.line)),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon(AppIcons.infoCircle, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.matchText.label.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
