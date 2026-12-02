import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_reveal.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "مين صوّت لمين" in `ImposterResult`: each voter, whom they voted for, a tick or a cross, and
/// what they scored; the imposter's own row is marked.
class ImposterVoteRows extends StatelessWidget {
  const ImposterVoteRows({
    required this.reveal,
    required this.voters,
    required this.youId,
    required this.nameOf,
    super.key,
  });

  final ImposterReveal reveal;

  /// In clue order.
  final List<String> voters;
  final String youId;
  final String Function(String participantId) nameOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final voter in voters) ...[
          _VoteRow(
            voter: nameOf(voter),
            isMe: voter == youId,
            isImposter: voter == reveal.imposterId,
            target: switch (reveal.votes[voter]) {
              null => l10n.imposterNoVote,
              final target when voter == reveal.imposterId =>
                l10n.imposterImposterVotesToo(nameOf(target)),
              final target => nameOf(target),
            },
            isOnImposter: reveal.votes[voter] == reveal.imposterId,
            points: reveal.pointsByParticipant[voter] ?? 0,
          ),
          const SizedBox(height: MatchSpacing.tiny),
        ],
      ],
    );
  }
}

class _VoteRow extends StatelessWidget {
  const _VoteRow({
    required this.voter,
    required this.isMe,
    required this.isImposter,
    required this.target,
    required this.isOnImposter,
    required this.points,
  });

  final String voter;
  final bool isMe;
  final bool isImposter;
  final String target;
  final bool isOnImposter;
  final int points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRight = !isImposter && isOnImposter;
    final mark = isImposter
        ? NightMatchColors.disabled
        : isRight
        ? NightMatchColors.right
        : NightMatchColors.wrong;
    return Container(
      height: 34,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: isImposter
              ? NightMatchColors.wrong.withValues(alpha: 0.55)
              : NightMatchColors.raised,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Text(
              voter,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.label.copyWith(
                fontSize: 12.5,
                color: isMe ? NightMatchColors.accent : NightMatchColors.ink,
              ),
            ),
          ),
          const AppIcon(
            AppIcons.arrowEndSmall,
            size: 14,
            color: NightMatchColors.muted,
          ),
          const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Text(
              target,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.body.copyWith(
                fontSize: 12.5,
                color: isOnImposter
                    ? NightMatchColors.wrong
                    : NightMatchColors.muted,
              ),
            ),
          ),
          Semantics(
            label: isImposter
                ? l10n.imposterTag
                : isRight
                ? l10n.imposterVoteRight
                : l10n.imposterVoteWrong,
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: mark, shape: BoxShape.circle),
              child: isImposter
                  ? null
                  : AppIcon(
                      isRight ? AppIcons.check : AppIcons.crossSmall,
                      size: 11,
                      color: NightMatchColors.pitchNight,
                    ),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              l10n.imposterPoints(points),
              textAlign: TextAlign.end,
              style: context.matchText.digits.copyWith(
                fontSize: 13,
                color: points > 0
                    ? NightMatchColors.accent
                    : NightMatchColors.disabled,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
