import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/minefield_world.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_category_format.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_feed_card.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_notice_banner.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_turn_header.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Active turns phase of `MINES` (`MinesMyTurn`, `MinesDetector`, `MinesBoom`,
/// `MinesBotTurn`).
class MinesTurnsView extends StatelessWidget {
  const MinesTurnsView({
    required this.battle,
    required this.round,
    required this.config,
    required this.detectorUsesLeft,
    required this.scanMode,
    required this.isBusy,
    required this.onToggleDetector,
    required this.onSubmit,
    this.banner,
    super.key,
  });

  final BattleState battle;
  final MinesRound round;
  final MinesDisplayConfig config;
  final int detectorUsesLeft;
  final bool scanMode;
  final bool isBusy;
  final VoidCallback onToggleDetector;
  final ValueChanged<String> onSubmit;
  final MinesBanner? banner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = formatMinesCategory(round.criteria, l10n);
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    final isMyTurn = round.turnParticipantId == battle.youParticipantId;

    final myHearts =
        round.heartsByParticipant[battle.youParticipantId] ?? config.maxHearts;
    final rivalHearts = rival == null
        ? config.maxHearts
        : (round.heartsByParticipant[rival.participantId] ?? config.maxHearts);
    final myMinesLeft =
        round.minesLeftByParticipant[battle.youParticipantId] ??
        round.yourMines.where((m) => !m.hasExploded).length;
    final rivalMinesLeft = rival == null
        ? config.minesPerPlayer
        : (round.minesLeftByParticipant[rival.participantId] ??
              config.minesPerPlayer);
    final safeApprox = round.answersLeft == null
        ? null
        : (round.answersLeft! - myMinesLeft - rivalMinesLeft).clamp(0, 999);
    final worldMode = switch (banner?.kind) {
      MinesBannerKind.boom => MinefieldMode.boom,
      MinesBannerKind.radarMine => MinefieldMode.scan,
      _ =>
        scanMode
            ? MinefieldMode.scan
            : isMyTurn
            ? MinefieldMode.play
            : MinefieldMode.rival,
    };

    return ServerClockTicker(
      builder: (context, serverNow) {
        final turnClock = formatClock(
          round.turnDeadlineAt == null
              ? 0
              : countSecondsLeft(round.turnDeadlineAt!, serverNow),
        );
        return BattleScaffold(
          world: MinefieldWorld(mode: worldMode),
          bar: BattleBarOfState(battle: battle),
          body: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.extraLarge,
              MatchSpacing.small,
              MatchSpacing.extraLarge,
              MatchSpacing.medium,
            ),
            child: Column(
              children: [
                MinesTurnHeader(
                  category: category,
                  maxHearts: config.maxHearts,
                  myHearts: myHearts,
                  rivalHearts: rivalHearts,
                  myMinesLeft: myMinesLeft,
                  rivalMinesLeft: rivalMinesLeft,
                  safeApprox: safeApprox,
                  isMyTurn: isMyTurn,
                  rivalName: rivalName,
                  turnClock: turnClock,
                  detectorUsesLeft: detectorUsesLeft,
                  detectorCostSeconds: config.detectorCostSeconds,
                  scanMode: scanMode,
                  isBoom: banner?.kind == MinesBannerKind.boom,
                  yourMines: round.yourMines,
                  onToggleDetector: onToggleDetector,
                ),
                if (banner case final activeBanner?) ...[
                  const SizedBox(height: MatchSpacing.small),
                  MinesNoticeBanner(banner: activeBanner),
                ],
                const SizedBox(height: MatchSpacing.small),
                Expanded(
                  child: MinesFeedCard(
                    saidAnswers: round.saidAnswers,
                    explodedMines: round.explodedMines,
                    youParticipantId: battle.youParticipantId,
                    rivalName: rivalName,
                  ),
                ),
              ],
            ),
          ),
          answerBar: isMyTurn
              ? AnswerBar(
                  prompt: scanMode
                      ? l10n.minesDetectorPrompt(config.detectorCostSeconds)
                      : l10n.minesAnswerPrompt(category),
                  placeholder: scanMode
                      ? l10n.minesDetectorPlaceholder
                      : l10n.minesAnswerPlaceholder,
                  sendLabel: scanMode
                      ? l10n.minesDetectorSend
                      : l10n.minesAnswerSend,
                  deadline: round.turnDeadlineAt,
                  totalTime: config.turnDuration,
                  isEnabled: !isBusy,
                  accent: scanMode
                      ? NightMatchColors.yellowCard
                      : NightMatchColors.amber,
                  onSubmitted: onSubmit,
                )
              : Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    MatchSpacing.extraLarge,
                    0,
                    MatchSpacing.extraLarge,
                    MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: MatchSpacing.large,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: NightMatchColors.card,
                      borderRadius: BorderRadius.circular(MatchRadius.large),
                      border: Border.all(
                        color: NightMatchColors.rival.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.minesRivalWaiting(rivalName),
                            style: context.matchText.label.copyWith(
                              color: NightMatchColors.rival,
                            ),
                          ),
                        ),
                        const SizedBox(width: MatchSpacing.small),
                        Text(
                          turnClock,
                          style: context.matchText.digits.copyWith(
                            fontSize: 18,
                            color: NightMatchColors.rival,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
