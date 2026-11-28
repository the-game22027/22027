import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/view_models/mines_rules.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/minefield_world.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_category_format.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_feed_card.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_notice_banner.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_rival_waiting_card.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_turn_header.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Active turns phase of `MINES` (`MinesMyTurn`, `MinesDetector`, `MinesBoom`,
/// `MinesBotTurn`).
class MinesTurnsView extends StatelessWidget {
  const MinesTurnsView({
    required this.battle,
    required this.round,
    required this.rules,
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
  final MinesRules rules;

  /// `null` hides the detector: the server has not said how many uses you have.
  final int? detectorUsesLeft;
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
        round.heartsByParticipant[battle.youParticipantId] ?? rules.maxHearts;
    final rivalHearts = rival == null
        ? null
        : round.heartsByParticipant[rival.participantId] ?? rules.maxHearts;
    final myMinesLeft =
        round.minesLeftByParticipant[battle.youParticipantId] ??
        round.yourMines.where((m) => !m.hasExploded).length;
    // Before the first answer the server has not sent minesLeft: every mine is still live.
    final rivalMinesLeft = rival == null
        ? null
        : round.minesLeftByParticipant[rival.participantId] ??
              rules.minesPerPlayer;
    // `08` §10 item 9: "safe answers left ≈ answersLeft − both minesLeft", approximate on purpose.
    final answersLeft = round.answersLeft;
    final safeApprox = answersLeft == null || rivalMinesLeft == null
        ? null
        : (answersLeft - myMinesLeft - rivalMinesLeft).clamp(0, answersLeft);
    final scanCostSeconds = rules.detectorCostSeconds;
    final isScanning = scanMode && scanCostSeconds != null;
    final worldMode = switch (banner?.kind) {
      MinesBannerKind.boom => MinefieldMode.boom,
      MinesBannerKind.radarMine => MinefieldMode.scan,
      _ =>
        isScanning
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
                  maxHearts: rules.maxHearts,
                  myHearts: myHearts,
                  rivalHearts: rivalHearts,
                  myMinesLeft: myMinesLeft,
                  rivalMinesLeft: rivalMinesLeft,
                  safeApprox: safeApprox,
                  isMyTurn: isMyTurn,
                  rivalName: rivalName,
                  turnClock: turnClock,
                  detectorUsesLeft: detectorUsesLeft,
                  detectorCostSeconds: scanCostSeconds,
                  scanMode: isScanning,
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
                  prompt: isScanning
                      ? l10n.minesDetectorPrompt(scanCostSeconds)
                      : l10n.minesAnswerPrompt(category),
                  placeholder: isScanning
                      ? l10n.minesDetectorPlaceholder
                      : l10n.minesAnswerPlaceholder,
                  sendLabel: isScanning
                      ? l10n.minesDetectorSend
                      : l10n.minesAnswerSend,
                  deadline: round.turnDeadlineAt,
                  totalTime: rules.turnDuration,
                  isEnabled: !isBusy,
                  accent: isScanning
                      ? NightMatchColors.yellowCard
                      : NightMatchColors.amber,
                  onSubmitted: onSubmit,
                )
              : MinesRivalWaitingCard(
                  rivalName: rivalName,
                  turnClock: turnClock,
                ),
        );
      },
    );
  }
}
