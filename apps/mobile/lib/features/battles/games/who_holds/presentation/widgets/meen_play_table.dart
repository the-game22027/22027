import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_card.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Renders one rival's slot on `MeenPlay` (`rival`, `target`, `caught`, or `picking`).
Widget buildMeenRivalCard({
  required BattleState battle,
  required WhoHoldsRound round,
  required String rivalId,
  required String? activeTargetId,
  required AppLocalizations l10n,
  required VoidCallback onSelectTarget,
}) {
  final name = meenParticipantName(battle, rivalId, l10n.battleYou);
  final score = round.seatOf(rivalId).count;
  final card = round.cardOf(rivalId);
  final avatarUrl = battle.findPlayer(rivalId)?.avatarUrl;
  final caught = round.recentCaught[rivalId];

  if (card == null && caught != null) {
    final youGuessed = caught.guesserId == battle.youParticipantId;
    return MeenCard(
      key: Key('meen-card-$rivalId'),
      look: MeenCardLook.caught,
      playerName: name,
      avatarUrl: avatarUrl,
      score: score,
      shownLabel: caught.card.shown.label,
      tiles: caught.card.tiles,
      answer: caught.entityName,
      statusOverride: youGuessed
          ? l10n.whoHoldsCardStatusPointsForYou(caught.points)
          : null,
    );
  }
  if (card == null) {
    return MeenCard(
      key: Key('meen-card-$rivalId'),
      look: MeenCardLook.picking,
      playerName: name,
      avatarUrl: avatarUrl,
      score: score,
    );
  }
  return MeenCard(
    key: Key('meen-card-$rivalId'),
    look: activeTargetId == rivalId ? MeenCardLook.target : MeenCardLook.rival,
    playerName: name,
    avatarUrl: avatarUrl,
    score: score,
    shownLabel: card.shown.label,
    tiles: card.tiles,
    onTap: onSelectTarget,
  );
}

/// Builds the play-phase [AnswerBar] (repick, locked, or guess).
Widget buildMeenPlayAnswerBar({
  required AppLocalizations l10n,
  required BattleState battle,
  required WhoHoldsRound round,
  required String? validTarget,
  required bool isLocked,
  required bool showRepickInBar,
  required ValueChanged<String> onRepick,
  required void Function(String targetId, int cardNo, String text) onGuess,
}) {
  if (showRepickInBar) {
    return AnswerBar(
      key: const ValueKey('repick-bar'),
      prompt: l10n.whoHoldsPlayRepickPrompt,
      placeholder: l10n.whoHoldsPickPrompt,
      sendLabel: l10n.whoHoldsPickConfirm,
      deadline: round.repickDeadlineAt,
      totalTime: const Duration(seconds: 20),
      accent: NightMatchColors.yellowCard,
      onSubmitted: onRepick,
    );
  }
  if (isLocked) {
    return AnswerBar(
      key: const ValueKey('locked-bar'),
      prompt: l10n.whoHoldsPlayLockedPrompt,
      placeholder: l10n.whoHoldsPlayGuessPlaceholder,
      sendLabel: l10n.whoHoldsPlayWaitButton,
      deadline: round.lockedUntil,
      totalTime: Duration(milliseconds: round.wrongLockMs),
      isEnabled: false,
      accent: NightMatchColors.wrong,
      onSubmitted: (_) {},
    );
  }
  final targetCard = validTarget == null ? null : round.cardOf(validTarget);
  final prompt = validTarget == null
      ? l10n.whoHoldsPlayPickAnotherPrompt
      : l10n.whoHoldsPlayGuessPrompt(
          meenParticipantName(battle, validTarget, l10n.battleYou),
        );
  return AnswerBar(
    key: ValueKey('guess-bar-${validTarget ?? "none"}'),
    prompt: prompt,
    placeholder: l10n.whoHoldsPlayGuessPlaceholder,
    sendLabel: l10n.whoHoldsPlayGuessButton,
    deadline: round.nextFlipAt,
    totalTime: Duration(milliseconds: round.flipMs),
    isEnabled: targetCard != null,
    accent: NightMatchColors.yellowCard,
    onSubmitted: (text) {
      if (validTarget != null && targetCard != null) {
        onGuess(validTarget, targetCard.cardNo, text);
      }
    },
  );
}
