import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The question in full and its answer, from the server's `round:result` (artboards
/// `BuzzerResult`, `BuzzerRoundLost`).
class BuzzerAnswerCard extends StatelessWidget {
  const BuzzerAnswerCard({required this.result, super.key});

  final RoundEnded result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reveal = JsonObjectReader(result.reveal, 'round:result.reveal');
    final question = reveal.readStringList('steps').join(' ');
    final answer = reveal.readOptionalObject('answer');
    final answerText =
        answer?.readOptionalString('name') ??
        answer?.readOptionalInt('number')?.toString() ??
        '';
    return SolidCard(
      padding: const EdgeInsetsDirectional.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(question, style: context.matchText.body.copyWith(fontSize: 17)),
          const Divider(height: 24, color: NightMatchColors.faintLine),
          Row(
            children: [
              PlayerAvatar(
                initials: findInitialsOfName(answerText),
                size: 48,
                isMe: true,
              ),
              const SizedBox(width: MatchSpacing.medium),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.battleBuzzerAnswerLabel,
                    style: context.matchText.caption.copyWith(
                      color: NightMatchColors.muted,
                    ),
                  ),
                  Text(
                    answerText,
                    style: context.matchText.title.copyWith(fontSize: 22),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One player's line under the answer: name and the round's points from the server.
class BuzzerPointsLine extends StatelessWidget {
  const BuzzerPointsLine({
    required this.name,
    required this.points,
    required this.color,
    super.key,
  });

  final String name;
  final int points;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 14,
      vertical: 12,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(name, style: context.matchText.label),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            points > 0 ? '+$points' : '$points',
            style: context.matchText.digits.copyWith(
              fontSize: 18,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}
