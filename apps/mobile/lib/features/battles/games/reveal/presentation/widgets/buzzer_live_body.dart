import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';
import 'package:the_game/features/battles/games/reveal/presentation/actions/reveal_actions.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_button.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_notice_card.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The middle of the buzzer screen while a round is live: the question, then what is happening
/// (the buzzer, my buzz, the rival's buzz, a wrong answer).
class BuzzerLiveBody extends ConsumerWidget {
  const BuzzerLiveBody({required this.battle, required this.moment, super.key});

  final BattleState battle;
  final BuzzerMoment moment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    String nameOf(String participantId) =>
        battle.findPlayer(participantId)?.displayName ?? '';
    void buzz() => ref.read(battleSessionProvider.notifier).reveal.buzz();
    final (round, flow, notice, lower) = switch (moment) {
      BuzzerRevealing(:final round, :final rivalWrongAnswer?) => (
        round,
        BuzzerRevealFlow.goingOn,
        BuzzerNoticeCard.wrong(
          title: _describeRivalWrong(l10n, rivalWrongAnswer, nameOf),
          body: l10n.battleBuzzerRivalOut(
            nameOf(rivalWrongAnswer.participantId),
          ),
        ),
        _BuzzerWithWorth(round.pointsIfCorrect, onBuzz: buzz),
      ),
      BuzzerRevealing(:final round) => (
        round,
        BuzzerRevealFlow.running,
        round.pointsIfCorrect == null
            ? null
            : Center(child: BuzzerWorthPill(points: round.pointsIfCorrect!)),
        BuzzerButton(hint: l10n.battleBuzzerRule, onBuzz: buzz),
      ),
      BuzzerAnswering(:final round) => (
        round,
        BuzzerRevealFlow.paused,
        null,
        _YouBuzzed(points: round.pointsIfCorrect),
      ),
      BuzzerRivalAnswering(:final round, :final rivalParticipantId) => (
        round,
        BuzzerRevealFlow.paused,
        BuzzerNoticeCard(
          title: l10n.battleBuzzerRivalBuzzed(nameOf(rivalParticipantId)),
          body: l10n.battleBuzzerRivalBuzzedHint,
          edge: NightMatchColors.rival,
          leading: PlayerAvatar(
            initials: findInitialsOfName(nameOf(rivalParticipantId)),
            avatarUrl: battle.findPlayer(rivalParticipantId)?.avatarUrl,
            size: 40,
          ),
          trailing: round.answerDeadlineAt == null
              ? null
              : ServerClockTicker(
                  builder: (context, now) => Text(
                    '0:${countSecondsLeft(round.answerDeadlineAt!, now).toString().padLeft(2, '0')}',
                    style: context.matchText.digits.copyWith(
                      fontSize: 22,
                      color: NightMatchColors.rival,
                    ),
                  ),
                ),
        ),
        BuzzerButton(hint: l10n.battleBuzzerWaitHint),
      ),
      BuzzerLockedOut(:final round, :final myWrongAnswer) => (
        round,
        BuzzerRevealFlow.goingOn,
        BuzzerNoticeCard.wrong(
          title: _describeMyWrong(l10n, myWrongAnswer),
          body: l10n.battleBuzzerMyOut,
        ),
        BuzzerButton(hint: l10n.battleBuzzerLockedHint),
      ),
      BuzzerRoundOver() || BuzzerWaiting() => throw StateError('not live'),
    };
    final intervalMs = battle.publicConfig['revealIntervalMs'];
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 24),
      children: [
        BuzzerQuestionCard(
          round: round,
          flow: flow,
          isHighlighted: moment is BuzzerAnswering,
          revealIntervalMs: intervalMs is num ? intervalMs.toInt() : null,
        ),
        if (notice != null) ...[
          const SizedBox(height: MatchSpacing.extraLarge),
          notice,
        ],
        const SizedBox(height: MatchSpacing.huge),
        lower,
      ],
    );
  }
}

String _describeRivalWrong(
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

String _describeMyWrong(AppLocalizations l10n, WrongAnswerGiven? wrong) {
  if (wrong == null) return l10n.battleBuzzerMyWrongNoAnswer;
  if (wrong.hasTimedOut) return l10n.battleBuzzerMyTimedOut;
  final said = wrong.answer?.displayLabel;
  return said == null
      ? l10n.battleBuzzerMyWrongNoAnswer
      : l10n.battleBuzzerMyWrong(said);
}

/// After the rival's mistake: the buzzer first, then what a correct answer is worth now.
class _BuzzerWithWorth extends StatelessWidget {
  const _BuzzerWithWorth(this.points, {required this.onBuzz});

  final int? points;
  final VoidCallback onBuzz;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      BuzzerButton(onBuzz: onBuzz),
      if (points != null) BuzzerWorthPill(points: points!),
    ],
  );
}

class _YouBuzzed extends StatelessWidget {
  const _YouBuzzed({required this.points});

  final int? points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          Text(
            l10n.battleBuzzerYouBuzzed,
            style: context.matchText.headline.copyWith(
              fontSize: 36,
              color: NightMatchColors.accent,
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          Text(
            points == null
                ? l10n.battleBuzzerYouBuzzedHintNoPoints
                : l10n.battleBuzzerYouBuzzedHint(points!),
            textAlign: TextAlign.center,
            style: context.matchText.body.copyWith(
              fontSize: 14,
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
