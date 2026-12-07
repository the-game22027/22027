import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The vote (`ImposterVote`): every other player as a button, yours in red; how many voted (never
/// for whom), and that your vote can change until the deadline.
class ImposterVotePanel extends StatelessWidget {
  const ImposterVotePanel({
    required this.options,
    required this.votedCount,
    required this.playerCount,
    required this.yourVote,
    required this.nameOf,
    required this.onVote,
    this.avatarUrlOf,
    super.key,
  });

  /// Everyone but you, in table order.
  final List<String> options;
  final int votedCount;
  final int playerCount;
  final String? yourVote;
  final String Function(String participantId) nameOf;
  final String? Function(String participantId)? avatarUrlOf;

  /// Null while a vote is being sent.
  final ValueChanged<String>? onVote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.wrong.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n.imposterVoteTitle,
                  style: context.matchText.headline.copyWith(
                    fontSize: 28,
                    height: 1.1,
                  ),
                ),
              ),
              Text(
                l10n.imposterVotedCount(votedCount, playerCount),
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: MatchSpacing.small,
              runSpacing: MatchSpacing.small,
              children: [
                for (final participantId in options)
                  SizedBox(
                    width: (box.maxWidth - MatchSpacing.small) / 2,
                    child: _VoteButton(
                      name: nameOf(participantId),
                      avatarUrl: avatarUrlOf?.call(participantId),
                      isPicked: participantId == yourVote,
                      onTap: onVote == null
                          ? null
                          : () => onVote!(participantId),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${yourVote == null ? l10n.imposterVoteNone : l10n.imposterVoteYours(nameOf(yourVote!))} '
            '${l10n.imposterVoteHidden}',
            style: context.matchText.caption.copyWith(
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.name,
    required this.isPicked,
    this.avatarUrl,
    this.onTap,
  });

  final String name;
  final String? avatarUrl;
  final bool isPicked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isPicked,
    button: true,
    child: Material(
      color: isPicked ? NightMatchColors.wrong : NightMatchColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        side: BorderSide(
          color: isPicked ? NightMatchColors.wrong : NightMatchColors.line,
          width: isPicked ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium,
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isPicked
                        ? NightMatchColors.pitchNight.withValues(alpha: 0.25)
                        : NightMatchColors.raisedHigh,
                    shape: BoxShape.circle,
                  ),
                  child: AvatarPhoto(
                    url: avatarUrl,
                    size: 28,
                    fallback: Text(
                      findInitialsOfName(name).replaceAll(' ', ''),
                      style: context.matchText.label.copyWith(
                        fontSize: 10.5,
                        color: isPicked
                            ? NightMatchColors.pitchNight
                            : NightMatchColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: MatchSpacing.small),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.matchText.label.copyWith(
                      fontSize: 14,
                      color: isPicked
                          ? NightMatchColors.pitchNight
                          : NightMatchColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
