import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_round_result.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The round is over (artboards `BuzzerResult`, `BuzzerRoundLost`): who got it, the answer,
/// each player's submitted answer and points, and when the next round starts.
class BuzzerResultBody extends StatelessWidget {
  const BuzzerResultBody({
    required this.battle,
    required this.moment,
    super.key,
  });

  final BattleState battle;
  final BuzzerRoundOver moment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = moment.result;
    final me = findMyPlayer(battle);
    final others = [
      for (final player in battle.players)
        if (player.participantId != battle.youParticipantId) player,
    ];
    final winner = others
        .where((p) => result.winnerParticipantIds.contains(p.participantId))
        .firstOrNull;
    final (headline, color) = moment.didIWin
        ? (l10n.battleBuzzerRight, NightMatchColors.right)
        : winner != null
        ? (
            l10n.battleBuzzerRivalGotIt(winner.displayName),
            NightMatchColors.rival,
          )
        : (l10n.battleBuzzerNobodyGotIt, NightMatchColors.muted);
    int pointsOf(String? id) => result.pointsByParticipant[id] ?? 0;
    final playerAnswers = readBuzzerPlayerAnswers(result.reveal);
    final myPoints = pointsOf(me?.participantId);
    final myAnswer = playerAnswers[me?.participantId];
    final nextRoundAt = _findNextRoundAt(battle);
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 34),
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Text(
                headline,
                textAlign: TextAlign.center,
                style: context.matchText.headline.copyWith(
                  fontSize: moment.didIWin ? 52 : 48,
                  color: color,
                ),
              ),
              if (moment.didIWin)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '+$myPoints',
                    style: context.matchText.digits.copyWith(
                      fontSize: 28,
                      color: NightMatchColors.accent,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.extraLarge),
        BuzzerAnswerCard(result: result),
        const SizedBox(height: MatchSpacing.large),
        BuzzerPointsLine(
          name: l10n.battleYou,
          answerNote: myAnswer == null
              ? null
              : l10n.battleBuzzerYouSaid(myAnswer),
          points: myPoints,
          color: myPoints > 0
              ? NightMatchColors.accent
              : NightMatchColors.muted,
        ),
        for (final other in others) ...[
          const SizedBox(height: MatchSpacing.small),
          BuzzerPointsLine(
            name: other.displayName,
            answerNote: switch (playerAnswers[other.participantId]) {
              final said? => l10n.battleBuzzerPlayerSaid(said),
              null => null,
            },
            points: pointsOf(other.participantId),
            color: result.winnerParticipantIds.contains(other.participantId)
                ? NightMatchColors.rival
                : NightMatchColors.muted,
          ),
        ],
        if (nextRoundAt != null) ...[
          const SizedBox(height: MatchSpacing.extraLarge),
          ServerClockTicker(
            builder: (context, now) =>
                _NextRoundIn(seconds: countSecondsLeft(nextRoundAt, now)),
          ),
        ],
      ],
    );
  }
}

/// When the next round of this segment starts: the result time plus the server's pause. Null
/// after the segment's last round (its end screen follows).
DateTime? _findNextRoundAt(BattleState battle) {
  final pauseMs = battle.publicConfig['betweenRoundsMs'];
  final segment = battle.segments
      .where((segment) => segment.segmentNo == battle.currentSegmentNo)
      .firstOrNull;
  final roundCount = segment?.roundCount ?? battle.publicConfig['roundCount'];
  final last = battle.finishedRounds.lastOrNull;
  if (pauseMs is! num || roundCount is! num || last == null) return null;
  if (battle.roundsStartedInSegment >= roundCount) return null;
  return last.serverTime.add(Duration(milliseconds: pauseMs.toInt()));
}

class _NextRoundIn extends StatelessWidget {
  const _NextRoundIn({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) => Container(
    height: 56,
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      border: Border.all(color: NightMatchColors.line),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppLocalizations.of(context).battleBuzzerNextRoundIn,
          style: context.matchText.button,
        ),
        const SizedBox(width: MatchSpacing.small),
        Text(
          '$seconds',
          style: context.matchText.digits.copyWith(
            color: NightMatchColors.accent,
          ),
        ),
      ],
    ),
  );
}
