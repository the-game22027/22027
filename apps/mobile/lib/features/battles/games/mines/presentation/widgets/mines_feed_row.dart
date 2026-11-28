import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Single judged answer row inside `MinesFeedCard`.
class MinesFeedRow extends StatelessWidget {
  const MinesFeedRow({
    required this.item,
    required this.explodedMines,
    required this.youParticipantId,
    required this.rivalName,
    super.key,
  });

  final MinesSaidAnswer item;
  final List<ExplodedMine> explodedMines;
  final String youParticipantId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMe = item.participantId == youParticipantId;
    final speaker = isMe ? l10n.minesYouLabel : rivalName;
    final whoColor = isMe ? NightMatchColors.amber : NightMatchColors.rival;

    final title = switch (item.outcome) {
      MinesAnswerOutcome.timeout => l10n.minesFeedTimeoutName,
      _ => item.player?.name ?? l10n.minesFeedUnknownPlayer,
    };

    final (badge, badgeBg, badgeFg, edge, sub) = switch (item.outcome) {
      MinesAnswerOutcome.safe => (
        l10n.minesAnswerBadgeSafe,
        NightMatchColors.right.withValues(alpha: 0.14),
        NightMatchColors.right,
        NightMatchColors.right.withValues(alpha: 0.22),
        l10n.minesFeedSubSafe(speaker),
      ),
      MinesAnswerOutcome.mine => (
        l10n.minesAnswerBadgeMine,
        NightMatchColors.wrong.withValues(alpha: 0.18),
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.55),
        _mineSubtitle(l10n, speaker, isMe),
      ),
      MinesAnswerOutcome.repeated => (
        l10n.minesAnswerBadgeRepeated,
        NightMatchColors.wrong.withValues(alpha: 0.16),
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.35),
        l10n.minesFeedSubRepeated(speaker),
      ),
      MinesAnswerOutcome.timeout => (
        l10n.minesAnswerBadgeTimeout,
        NightMatchColors.wrong.withValues(alpha: 0.16),
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.35),
        l10n.minesFeedSubTimeout(speaker),
      ),
      _ => (
        l10n.minesAnswerBadgeWrong,
        NightMatchColors.wrong.withValues(alpha: 0.16),
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.35),
        l10n.minesFeedSubWrong(speaker),
      ),
    };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: edge),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 22,
            decoration: BoxDecoration(
              color: whoColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.label,
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.caption.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          DecoratedBox(
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 9,
                vertical: 3,
              ),
              child: Text(
                badge,
                style: context.matchText.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: badgeFg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _mineSubtitle(AppLocalizations l10n, String speaker, bool isMe) {
    final entityId = item.player?.entityId;
    final match = explodedMines
        .where((m) => m.player.entityId == entityId)
        .firstOrNull;
    if (match?.buriedByParticipantId == youParticipantId || !isMe) {
      return l10n.minesFeedSubMineSelf(speaker);
    }
    return l10n.minesFeedSubMine(speaker, rivalName);
  }
}
