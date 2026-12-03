import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Your pass (`OneTwoMyPass`): the offered pass types as buttons, each with the question it
/// asks the rival. The counts are never shown (DEC-81).
class OneTwoOfferPicker extends StatelessWidget {
  const OneTwoOfferPicker({
    required this.offer,
    required this.ballName,
    required this.rivalName,
    required this.onPass,
    super.key,
  });

  final List<String> offer;
  final String ballName;
  final String rivalName;

  /// Null while a pass is being sent.
  final ValueChanged<String>? onPass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.oneTwoPickTitle(rivalName),
                style: context.matchText.label.copyWith(
                  fontSize: 12,
                  color: NightMatchColors.accent,
                ),
              ),
            ),
            Text(
              l10n.oneTwoPickHint,
              style: context.matchText.caption.copyWith(fontSize: 12),
            ),
          ],
        ),
        for (final passType in offer) ...[
          const SizedBox(height: MatchSpacing.small),
          Material(
            color: NightMatchColors.raised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              side: BorderSide(
                color: NightMatchColors.accent.withValues(alpha: 0.55),
                width: 1.5,
              ),
            ),
            child: InkWell(
              onTap: onPass == null ? null : () => onPass!(passType),
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              child: _OfferRow(
                minHeight: 56,
                chip: describePassChip(passType, l10n),
                question: describePassQuestion(passType, ballName, l10n),
                style: context.matchText.label.copyWith(fontSize: 14),
              ),
            ),
          ),
        ],
        const SizedBox(height: MatchSpacing.small),
        Text(
          l10n.oneTwoPickNote,
          textAlign: TextAlign.center,
          style: context.matchText.caption.copyWith(
            fontSize: 11.5,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

/// The rival's pass (`OneTwoRivalPass`): the same offer, shown to you while they choose.
class OneTwoRivalPicking extends StatelessWidget {
  const OneTwoRivalPicking({
    required this.offer,
    required this.ballName,
    required this.rivalName,
    super.key,
  });

  final List<String> offer;
  final String ballName;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.oneTwoRivalPicking(rivalName),
            textAlign: TextAlign.center,
            style: context.matchText.label.copyWith(
              fontSize: 14,
              color: NightMatchColors.rival,
            ),
          ),
          for (final passType in offer) ...[
            const SizedBox(height: MatchSpacing.small),
            DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.raised,
                borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
                border: Border.all(
                  color: NightMatchColors.rival.withValues(alpha: 0.35),
                ),
              ),
              child: _OfferRow(
                minHeight: 44,
                chip: describePassChip(passType, l10n),
                question: describePassQuestion(passType, ballName, l10n),
                style: context.matchText.caption.copyWith(fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: MatchSpacing.small),
          Text(
            l10n.oneTwoRivalPickingNote,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _OfferRow extends StatelessWidget {
  const _OfferRow({
    required this.minHeight,
    required this.chip,
    required this.question,
    required this.style,
  });

  final double minHeight;
  final String chip;
  final String question;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: MatchSpacing.small,
      ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64),
            child: Pill(
              label: chip,
              background: NightMatchColors.raisedHigh,
              compact: true,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(question, style: style.copyWith(height: 1.4))),
        ],
      ),
    ),
  );
}
