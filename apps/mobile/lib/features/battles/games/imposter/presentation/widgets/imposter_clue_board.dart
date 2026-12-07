import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_clue_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "التلاميح بالدور" (`ImposterPlay`): one row per player in clue order, their clues of each
/// clue round, and from the reveal on the imposter's tag and the votes each player got.
class ImposterClueBoard extends StatelessWidget {
  const ImposterClueBoard({
    required this.order,
    required this.clueRounds,
    required this.clues,
    required this.youId,
    required this.nameOf,
    required this.headerLine,
    this.turn,
    this.imposterId,
    this.votesFor,
    this.avatarUrlOf,
    super.key,
  });

  final List<String> order;
  final int clueRounds;
  final List<ImposterClue> clues;
  final String youId;
  final String Function(String participantId) nameOf;
  final String? Function(String participantId)? avatarUrlOf;
  final String headerLine;

  /// Whose clue it is now; null outside the clues.
  final ImposterTurnView? turn;

  /// From the reveal on.
  final String? imposterId;
  final int Function(String participantId)? votesFor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(10),
      decoration: BoxDecoration(
        color: NightMatchColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.imposterCluesTitle,
                  style: context.matchText.caption.copyWith(fontSize: 11.5),
                ),
              ),
              Text(
                headerLine,
                style: context.matchText.caption.copyWith(fontSize: 11.5),
              ),
            ],
          ),
          for (final participantId in order) ...[
            const SizedBox(height: 6),
            ImposterClueRow(
              participantId: participantId,
              isMe: participantId == youId,
              name: nameOf(participantId),
              avatarUrl: avatarUrlOf?.call(participantId),
              clueRounds: clueRounds,
              clues: clues,
              turn: turn,
              isImposter: participantId == imposterId,
              votes: votesFor?.call(participantId),
            ),
          ],
        ],
      ),
    );
  }
}
