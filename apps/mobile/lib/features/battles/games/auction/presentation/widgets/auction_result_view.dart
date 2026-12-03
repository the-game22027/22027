import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_reveal.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_world.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_result_names.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_settings.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// After a round (`AuctionResult`): who won it and how, the points, and the whole list marked
/// with who said each name. The server starts the next round; nothing to tap.
class AuctionResultView extends StatelessWidget {
  const AuctionResultView({
    required this.battle,
    required this.reveal,
    required this.listTitle,
    required this.pointsForYou,
    required this.isBattleOver,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final AuctionReveal reveal;
  final String listTitle;

  /// What the server gave you for the round, from `round:result`.
  final int pointsForYou;
  final bool isBattleOver;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rivalId = findRivalPlayer(battle)?.participantId ?? '';
    final rivalName = findRivalPlayer(battle)?.displayName ?? '';
    final isWon = reveal.winnerIds.contains(youId);
    final isBust = reveal.end == AuctionRoundEnd.bust;
    final isStolen = reveal.end == AuctionRoundEnd.stolen;
    final bid = reveal.bid ?? 0;
    // The one who fell is the one who did not win the proof's list, or in a bust, the prover.
    final provedBy = isStolen ? (isWon ? rivalId : youId) : null;
    final fellAt = reveal.countSaidBy(provedBy ?? (isWon ? youId : rivalId));
    final accent = isBust
        ? NightMatchColors.wrong
        : isStolen && isWon
        ? NightMatchColors.accent
        : isWon
        ? NightMatchColors.right
        : NightMatchColors.wrong;
    final headline = isBust
        ? l10n.auctionResultBust
        : isStolen
        ? (isWon
              ? l10n.auctionResultStolen
              : l10n.auctionResultRivalStole(rivalName))
        : isWon
        ? l10n.auctionResultProved
        : l10n.auctionResultRivalProved(rivalName);
    // In a bust the prover is the one with names said (a right steal would have won).
    final myNames = reveal.countSaidBy(youId);
    final rivalNames = reveal.countSaidBy(rivalId);
    final summary = isBust
        ? (myNames > 0
              ? l10n.auctionSummaryBustMine(myNames, bid)
              : rivalNames > 0
              ? l10n.auctionSummaryBust(rivalName, rivalNames, bid)
              : '')
        : isStolen
        ? (isWon
              ? l10n.auctionSummaryStolen(rivalName, fellAt, bid)
              : l10n.auctionSummaryRivalStole(rivalName, fellAt, bid))
        : isWon
        ? l10n.auctionSummaryProved(myNames, reveal.names.length)
        : l10n.auctionSummaryRivalProved(
            rivalName,
            rivalNames,
            reveal.names.length,
          );
    final target = AuctionSettings(battle.publicConfig).targetScore;
    return BattleScaffold(
      world: AuctionHallWorld(
        mode: isBust
            ? AuctionHallMode.bust
            : (isWon ? AuctionHallMode.win : AuctionHallMode.bust),
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(
        battle: battle,
        roundLabel: target == null
            ? null
            : l10n.auctionRoundLabel(reveal.roundNo, target),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.extraLarge + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              headline,
              textAlign: TextAlign.center,
              style: context.matchText.headline.copyWith(
                fontSize: 38,
                height: 1.1,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            summary,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isBust || pointsForYou <= 0
                ? l10n.auctionPointsNone
                : isStolen
                ? l10n.auctionPointsStolen(pointsForYou)
                : l10n.auctionPointsGained(pointsForYou),
            textAlign: TextAlign.center,
            style: context.matchText.digits.copyWith(
              fontSize: 20,
              color: isBust || pointsForYou <= 0
                  ? NightMatchColors.muted
                  : NightMatchColors.accent,
            ),
          ),
          const SizedBox(height: MatchSpacing.large),
          AuctionResultNames(
            title: listTitle,
            reveal: reveal,
            youId: youId,
            rivalName: rivalName,
          ),
          const SizedBox(height: MatchSpacing.large),
          if (!isBattleOver)
            Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NightMatchColors.raised,
                borderRadius: BorderRadius.circular(MatchRadius.medium),
                border: Border.all(color: NightMatchColors.line),
              ),
              child: Text(
                l10n.auctionNextRoundSoon,
                style: context.matchText.button,
              ),
            ),
          if (onReportQuestion != null)
            TextButton(
              onPressed: () => onReportQuestion!(reveal.questionId),
              style: TextButton.styleFrom(
                foregroundColor: NightMatchColors.muted,
                minimumSize: const Size.fromHeight(MatchSizes.touchTarget),
              ),
              child: Text(l10n.auctionReportLink),
            ),
        ],
      ),
    );
  }
}
