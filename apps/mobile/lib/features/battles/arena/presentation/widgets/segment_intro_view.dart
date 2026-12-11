import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_summary.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide_steps.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Between segments (artboard `SegmentIntro`): how the last one went, then the next game, how
/// it plays, and its rounds. The server starts the first round; nothing to tap.
class SegmentIntroView extends StatelessWidget {
  const SegmentIntroView({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guide = describeGameGuide(battle.gameType, l10n);
    final previous = findPreviousSegmentResultOfMine(battle);
    final segment = battle.segments
        .where((each) => each.segmentNo == battle.currentSegmentNo)
        .firstOrNull;
    return Scaffold(
      body: PitchWorld(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
            child: Column(
              children: [
                const Spacer(),
                if (previous != null) ...[
                  Pill(
                    label: previous.didWin
                        ? l10n.battleSegmentWonChip(
                            describeGameGuide(previous.gameType, l10n).name,
                            previous.placePoints,
                          )
                        : l10n.battleSegmentLostChip(
                            describeGameGuide(previous.gameType, l10n).name,
                          ),
                    color: previous.didWin
                        ? NightMatchColors.right
                        : NightMatchColors.muted,
                    dotColor: previous.didWin ? NightMatchColors.right : null,
                  ),
                  const SizedBox(height: MatchSpacing.medium),
                ],
                // The game's animated scene, large (games UX pass §10.4).
                ClipRRect(
                  borderRadius: BorderRadius.circular(MatchRadius.card),
                  child: SizedBox(
                    height: 168,
                    width: double.infinity,
                    child: GameArt(gameType: battle.gameType),
                  ),
                ),
                const SizedBox(height: MatchSpacing.large),
                Text(
                  l10n.battleSegmentNumber(battle.currentSegmentNo),
                  style: context.matchText.label.copyWith(
                    fontSize: 20,
                    color: NightMatchColors.accent,
                  ),
                ),
                const SizedBox(height: MatchSpacing.small),
                Text(
                  guide.name,
                  style: context.matchText.headline.copyWith(
                    fontSize: 56,
                    color: findGameAccentColor(battle.gameType),
                  ),
                ),
                const SizedBox(height: MatchSpacing.large),
                GameGuideSteps(steps: guide.steps),
                if (segment != null) ...[
                  const SizedBox(height: MatchSpacing.medium),
                  Text(
                    l10n.battleRoundsCount(segment.roundCount),
                    style: context.matchText.caption.copyWith(fontSize: 13),
                  ),
                ],
                const Spacer(),
                Text(
                  l10n.battleStartsSoon,
                  style: context.matchText.label.copyWith(
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
