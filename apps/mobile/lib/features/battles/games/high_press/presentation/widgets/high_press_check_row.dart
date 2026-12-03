import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_reveal_reader.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Per-card verification row inside `PressResult.dc.html`.
class HighPressCheckRow extends StatelessWidget {
  const HighPressCheckRow({
    required this.check,
    required this.youId,
    required this.rivalName,
    required this.hasNamedPlayer,
    super.key,
  });

  final HighPressCardCheck check;
  final String youId;
  final String rivalName;
  final bool hasNamedPlayer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (byText, byColor) = switch (check.addedBy) {
      null => (l10n.highPressBaseBadge, NightMatchColors.muted),
      final id when id == youId => (
        l10n.highPressAddedByMe,
        NightMatchColors.accent,
      ),
      _ => (l10n.highPressAddedByRival(rivalName), NightMatchColors.rival),
    };
    final (markBg, borderColor, icon) = switch (check.fits) {
      true => (
        NightMatchColors.right,
        NightMatchColors.right.withValues(alpha: 0.35),
        Icons.check_rounded,
      ),
      false => (
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.35),
        Icons.close_rounded,
      ),
      null => (NightMatchColors.raisedHigh, NightMatchColors.faintLine, null),
    };
    final evidenceText =
        check.evidence ??
        (check.fits == false && hasNamedPlayer
            ? l10n.highPressNotInRecords
            : '');
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.small),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(color: markBg, shape: BoxShape.circle),
            child: icon == null
                ? null
                : Icon(icon, size: 14, color: NightMatchColors.pitchNight),
          ),
          const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  check.card.label,
                  style: context.matchText.label.copyWith(fontSize: 12.5),
                ),
                Text(
                  byText,
                  style: context.matchText.caption.copyWith(
                    fontSize: 11,
                    color: byColor,
                  ),
                ),
              ],
            ),
          ),
          if (evidenceText.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(
                evidenceText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.caption.copyWith(fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }
}

/// Named-player header inside `PressResult.dc.html`.
class HighPressNamedPlayerBanner extends StatelessWidget {
  const HighPressNamedPlayerBanner({
    required this.proverLabel,
    required this.playerName,
    required this.borderColor,
    super.key,
  });

  final String proverLabel;
  final String playerName;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 10,
      vertical: MatchSpacing.small,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: borderColor),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(proverLabel, style: context.matchText.caption),
        Flexible(
          child: Text(
            playerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.label.copyWith(fontSize: 15),
          ),
        ),
      ],
    ),
  );
}

/// Sample valid players card inside `PressResult.dc.html`.
class HighPressExamplesCard extends StatelessWidget {
  const HighPressExamplesCard({
    required this.title,
    required this.names,
    super.key,
  });

  final String title;
  final String names;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 10,
      vertical: MatchSpacing.small,
    ),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.matchText.caption.copyWith(
            color: NightMatchColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: MatchSpacing.tiny),
        Text(names, style: context.matchText.caption),
      ],
    ),
  );
}
