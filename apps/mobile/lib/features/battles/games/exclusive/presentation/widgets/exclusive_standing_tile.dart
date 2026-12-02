import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_room_summary.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What to write under a player's name: their exclusives, or the exclusives a friend burned.
String describeStandingDetail(
  ExclusiveRoomSummary summary,
  String participantId,
  AppLocalizations l10n,
) {
  final exclusives = summary.exclusivesByParticipant[participantId] ?? 0;
  if (exclusives > 0) return l10n.exclusiveEndExclusives(exclusives);
  final burned = summary.burnedByParticipant[participantId] ?? 0;
  return burned > 0 ? l10n.exclusiveEndBurned(burned) : '';
}

/// One player's line of the result: place, name, detail and points (artboard `ExclusiveEnd`).
class ExclusiveStandingTile extends StatelessWidget {
  const ExclusiveStandingTile({
    required this.place,
    required this.name,
    required this.points,
    required this.isMe,
    this.detail = '',
    super.key,
  });

  final int place;
  final String name;
  final int points;
  final String detail;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final color = isMe ? NightMatchColors.accent : NightMatchColors.rival;
    return Container(
      height: 58,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isMe
            ? NightMatchColors.accent.withValues(alpha: 0.08)
            : NightMatchColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isMe ? NightMatchColors.accent : NightMatchColors.faintLine,
          width: isMe ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$place',
              style: context.matchText.digits.copyWith(
                fontSize: 20,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: context.matchText.label.copyWith(fontSize: 16),
            ),
          ),
          Text(detail, style: context.matchText.caption),
          const SizedBox(width: 12),
          Text(
            '$points',
            style: context.matchText.digits.copyWith(
              fontSize: 24,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
