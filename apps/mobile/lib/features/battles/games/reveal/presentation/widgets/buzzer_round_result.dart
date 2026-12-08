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

/// Reads each player's shown answer label from `round:result.reveal.playerAnswers`, if present.
Map<String, String> readBuzzerPlayerAnswers(Map<String, Object?> reveal) {
  final raw = reveal['playerAnswers'];
  if (raw is! Map) return const {};
  final labels = <String, String>{};
  for (final entry in raw.entries) {
    final key = entry.key;
    final value = entry.value;
    if (key is! String || value is! Map) continue;
    final label =
        _readString(value['name']) ??
        (value['number'] is num ? value['number'].toString() : null) ??
        _readString(value['text']);
    if (label != null && label.isNotEmpty) labels[key] = label;
  }
  return labels;
}

String? _readString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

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
              Expanded(
                child: Column(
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
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One player's line under the answer: name, optional submitted answer, and round points.
class BuzzerPointsLine extends StatelessWidget {
  const BuzzerPointsLine({
    required this.name,
    required this.points,
    required this.color,
    this.answerNote,
    super.key,
  });

  final String name;
  final int points;
  final Color color;
  final String? answerNote;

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
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.matchText.label),
              if (answerNote != null) ...[
                const SizedBox(height: 2),
                Text(
                  answerNote!,
                  style: context.matchText.caption.copyWith(
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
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
