import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_notice_card.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_worth_pill.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The notice under the question for [moment]: what a right answer is worth, the rival's wrong
/// answer, the rival typing, or my wrong answer. Each kind has its own key, so the notice slot
/// fades from one to the next; null while I am answering.
Widget? buildBuzzerNotice(
  BuildContext context,
  BattleState battle,
  BuzzerMoment moment,
) {
  final l10n = AppLocalizations.of(context);
  String nameOf(String participantId) =>
      battle.findPlayer(participantId)?.displayName ?? '';
  return switch (moment) {
    BuzzerRevealing(:final rivalWrongAnswer?) => BuzzerNoticeCard.wrong(
      key: ValueKey('rival-wrong-${rivalWrongAnswer.seq}'),
      title: _describeRivalWrongAnswer(l10n, rivalWrongAnswer, nameOf),
      body: l10n.battleBuzzerRivalOut(nameOf(rivalWrongAnswer.participantId)),
    ),
    BuzzerRevealing(round: RevealRound(pointsIfCorrect: final points?)) =>
      Center(
        key: const ValueKey('worth'),
        child: BuzzerWorthPill(points: points),
      ),
    BuzzerRivalAnswering(:final round, :final rivalParticipantId) =>
      BuzzerNoticeCard(
        key: ValueKey('rival-buzz-$rivalParticipantId'),
        title: l10n.battleBuzzerRivalBuzzed(nameOf(rivalParticipantId)),
        body: l10n.battleBuzzerRivalBuzzedHint,
        edge: NightMatchColors.rival,
        leading: PlayerAvatar(
          initials: findInitialsOfName(nameOf(rivalParticipantId)),
          avatarUrl: battle.findPlayer(rivalParticipantId)?.avatarUrl,
          size: 40,
        ),
        trailing: switch (round.answerDeadlineAt) {
          final deadline? => _RivalSecondsLeft(deadline: deadline),
          null => null,
        },
      ),
    BuzzerLockedOut(:final myWrongAnswer) => PopIn(
      key: const ValueKey('my-wrong'),
      fromScale: 0.9,
      overshootScale: 1.03,
      child: BuzzerNoticeCard.myWrong(
        title: _describeMyWrongAnswer(l10n, myWrongAnswer),
        body: l10n.battleBuzzerMyOut,
      ),
    ),
    _ => null,
  };
}

String _describeRivalWrongAnswer(
  AppLocalizations l10n,
  WrongAnswerGiven wrong,
  String Function(String) nameOf,
) {
  final name = nameOf(wrong.participantId);
  if (wrong.hasTimedOut) return l10n.battleBuzzerRivalTimedOut(name);
  final said = wrong.answer?.displayLabel;
  return said == null
      ? l10n.battleBuzzerRivalWrongNoAnswer(name)
      : l10n.battleBuzzerRivalWrong(name, said);
}

String _describeMyWrongAnswer(AppLocalizations l10n, WrongAnswerGiven? wrong) {
  if (wrong == null) return l10n.battleBuzzerMyWrongNoAnswer;
  if (wrong.hasTimedOut) return l10n.battleBuzzerMyTimedOut;
  final said = wrong.answer?.displayLabel;
  return said == null
      ? l10n.battleBuzzerMyWrongNoAnswer
      : l10n.battleBuzzerMyWrong(said);
}

class _RivalSecondsLeft extends StatelessWidget {
  const _RivalSecondsLeft({required this.deadline});

  final DateTime deadline;

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, now) => Text(
      '0:${countSecondsLeft(deadline, now).toString().padLeft(2, '0')}',
      style: context.matchText.digits.copyWith(
        fontSize: 22,
        color: NightMatchColors.rival,
      ),
    ),
  );
}
