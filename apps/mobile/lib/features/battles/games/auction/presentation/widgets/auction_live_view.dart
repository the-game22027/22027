import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_bid_board.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_bid_controls.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_world.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_list_card.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_pick_view.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_proof_panel.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_settings.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_steal_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A round being played (`AuctionPlay`: picking, bidding, the proof, the all-in, the steal).
/// Everything shown is the server's: lists, bids, answers and clocks.
class AuctionLiveView extends StatelessWidget {
  const AuctionLiveView({
    required this.battle,
    required this.round,
    required this.draftBid,
    required this.onDraftBid,
    required this.onPick,
    required this.onBid,
    required this.onCall,
    required this.onAnswer,
    super.key,
  });

  final BattleState battle;
  final AuctionRound round;
  final int draftBid;
  final ValueChanged<int> onDraftBid;

  /// Null while a command is being sent.
  final ValueChanged<int>? onPick;
  final ValueChanged<int>? onBid;
  final VoidCallback? onCall;
  final ValueChanged<String> onAnswer;

  AuctionHallMode _hallMode() => switch (round.phase) {
    AuctionPhase.picking => AuctionHallMode.pick,
    AuctionPhase.bidding => AuctionHallMode.bid,
    AuctionPhase.proving =>
      round.isAllIn ? AuctionHallMode.allin : AuctionHallMode.prove,
    AuctionPhase.stealing || AuctionPhase.closed => AuctionHallMode.steal,
  };

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, serverNow) {
      final l10n = AppLocalizations.of(context);
      final settings = AuctionSettings(battle.publicConfig);
      final youId = battle.youParticipantId;
      final rivalName = findRivalPlayer(battle)?.displayName ?? '';
      final deadline = round.deadline;
      final secondsLeft = deadline == null
          ? 0
          : countSecondsLeft(deadline, serverNow);
      final target = settings.targetScore;
      final picked = round.lists[round.pickedList ?? 0];
      final turnId = round.turnParticipantId ?? round.pickerParticipantId;
      final isMyTurn = turnId == youId;
      final isProving = round.phase == AuctionPhase.proving;
      final isStealing = round.phase == AuctionPhase.stealing;
      final isMyProof = round.proverParticipantId == youId;
      final isMySteal = round.stealerParticipantId == youId;
      final Widget? bottom = switch (round.phase) {
        AuctionPhase.bidding when isMyTurn => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.screenGutter,
            0,
            MatchSpacing.screenGutter,
            MatchSpacing.large,
          ),
          child: AuctionBidControls(
            draftBid: draftBid,
            listSize: picked.answerCount,
            minBid: settings.minOpeningBid,
            currentBid: round.currentBid,
            allInPoints: settings.allInPoints,
            onChange: onDraftBid,
            onBid: onBid,
            onCall: onCall,
          ),
        ),
        AuctionPhase.proving when isMyProof => AnswerBar(
          prompt: round.isAllIn
              ? l10n.auctionBarAllInPrompt(
                  ((round.amount ?? 0) - round.saidNames.length).clamp(0, 99),
                )
              : l10n.auctionBarProofPrompt(
                  ((round.amount ?? 0) - round.saidNames.length).clamp(0, 99),
                ),
          placeholder: l10n.auctionBarProofPlaceholder,
          sendLabel: l10n.auctionBarSend,
          accent: round.isAllIn
              ? NightMatchColors.yellowCard
              : NightMatchColors.accent,
          deadline: deadline,
          totalTime: settings.proofMs == null
              ? null
              : Duration(milliseconds: settings.proofMs!),
          onSubmitted: onAnswer,
        ),
        AuctionPhase.stealing when isMySteal => AnswerBar(
          prompt: l10n.auctionStealBarPrompt,
          placeholder: l10n.auctionStealBarPlaceholder,
          sendLabel: l10n.auctionStealBarSend,
          accent: NightMatchColors.accent,
          deadline: deadline,
          totalTime: settings.stealMs == null
              ? null
              : Duration(milliseconds: settings.stealMs!),
          onSubmitted: onAnswer,
        ),
        _ => null,
      };
      return BattleScaffold(
        world: AuctionHallWorld(
          mode: _hallMode(),
          presence: WorldPresence.faint,
        ),
        bar: BattleBarOfState(
          battle: battle,
          roundLabel: target == null
              ? null
              : l10n.auctionRoundLabel(round.roundNo, target),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.screenGutter,
            MatchSpacing.tiny,
            MatchSpacing.screenGutter,
            MatchSpacing.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (round.phase == AuctionPhase.picking)
                AuctionPickView(
                  lists: round.lists,
                  isMyPick: round.pickerParticipantId == youId,
                  rivalName: rivalName,
                  secondsLeft: secondsLeft,
                  minBid: settings.minOpeningBid,
                  allInPoints: settings.allInPoints,
                  targetScore: target,
                  onPick: onPick,
                )
              else if (round.phase == AuctionPhase.bidding) ...[
                AuctionListCard(list: picked),
                const SizedBox(height: MatchSpacing.small),
                AuctionBidBoard(
                  round: round,
                  youId: youId,
                  rivalName: rivalName,
                  minBid: settings.minOpeningBid,
                  secondsLeft: secondsLeft,
                ),
                if (!isMyTurn) ...[
                  const SizedBox(height: MatchSpacing.medium),
                  AuctionRivalThinking(rivalName: rivalName),
                ],
              ] else if (isProving) ...[
                AuctionProofPanel(
                  round: round,
                  youId: youId,
                  rivalName: rivalName,
                  settings: settings,
                  secondsLeft: secondsLeft,
                ),
                if (!isMyProof) ...[
                  const SizedBox(height: MatchSpacing.small),
                  AuctionRivalProvingNote(rivalName: rivalName),
                ],
              ] else if (isStealing)
                AuctionStealView(
                  round: round,
                  youId: youId,
                  rivalName: rivalName,
                  secondsLeft: secondsLeft,
                ),
            ],
          ),
        ),
        answerBar: bottom,
      );
    },
  );
}
