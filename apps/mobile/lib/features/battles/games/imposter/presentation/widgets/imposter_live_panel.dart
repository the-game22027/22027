import 'package:flutter/material.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_clue_cards.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_reveal_cards.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_seats.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_settings.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_vote_panel.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Under the clue board: whose clue it is, your feed line, the vote, the reveal, or your guess.
class ImposterLivePanel extends StatelessWidget {
  const ImposterLivePanel({
    required this.battle,
    required this.round,
    required this.feed,
    required this.onVote,
    super.key,
  });

  final BattleState battle;
  final ImposterRound round;
  final (String, ImposterFeedTone)? feed;
  final ValueChanged<String>? onVote;

  /// Who speaks after the current turn, or null after the last one.
  String? _findNextSpeaker() {
    final turn = round.turn;
    if (turn == null) return null;
    final index = round.order.indexOf(turn.participantId);
    if (index + 1 < round.order.length) return round.order[index + 1];
    return turn.clueRound < round.clueRounds ? round.order.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    String nameOf(String id) => findImposterName(battle, id, l10n.imposterYou);
    final settings = ImposterSettings(battle.publicConfig);
    switch (round.phase) {
      case ImposterPhase.clues:
        final turn = round.turn;
        if (turn == null) return const SizedBox.shrink();
        if (turn.participantId == youId) {
          final (text, tone) =
              feed ?? (l10n.imposterFeedRule, ImposterFeedTone.muted);
          return ImposterFeedLine(text: text, tone: tone);
        }
        final next = _findNextSpeaker();
        final mySlot = round.order.indexOf(youId) + 1;
        return ImposterOthersTurnCard(
          speakerName: nameOf(turn.participantId),
          waitLine: next == null
              ? l10n.imposterWaitLine(mySlot)
              : l10n.imposterWaitLineNext(nameOf(next), mySlot),
        );
      case ImposterPhase.voting:
        return ImposterVotePanel(
          options: [
            for (final player in listImposterTable(battle))
              if (player.participantId != youId) player.participantId,
          ],
          votedCount: round.votedParticipantIds.length,
          playerCount: round.order.length,
          yourVote: round.yourVote,
          nameOf: nameOf,
          avatarUrlOf: (id) => battle.findPlayer(id)?.avatarUrl,
          onVote: onVote,
        );
      case ImposterPhase.guessing || ImposterPhase.closed:
        final isCaught = round.isCaught ?? false;
        if (isCaught && round.isImposter) {
          return ImposterMyGuessCard(guessPoints: settings.rightGuessPoints);
        }
        final imposterName = nameOf(round.imposterId ?? '');
        return ImposterRevealCard(
          title: round.isImposter
              ? l10n.imposterYouEscapedTitle
              : isCaught
              ? l10n.imposterCaughtTitle(imposterName)
              : l10n.imposterEscapedTitle,
          line: round.isImposter
              ? l10n.imposterYouEscapedLine
              : isCaught
              ? l10n.imposterCaughtLine(settings.guessSeconds)
              : l10n.imposterEscapedLine,
          isGood: isCaught != round.isImposter,
          isGuessing: isCaught && round.phase == ImposterPhase.guessing,
        );
    }
  }
}
