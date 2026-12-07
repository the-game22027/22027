import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The offered passes as the questions they ask, one per line: buttons on your pass, quiet rows
/// while the rival picks. The counts are never shown (DEC-81).
class OneTwoOfferList extends StatelessWidget {
  const OneTwoOfferList({
    required this.offer,
    required this.ballName,
    required this.passNo,
    this.onPass,
    super.key,
  });

  final List<String> offer;
  final String ballName;

  /// The pass's number, so both players read the same wording of each question.
  final int passNo;

  /// Null while the rival picks, or while your pass is being sent.
  final ValueChanged<String>? onPass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMine = onPass != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, passType) in offer.indexed) ...[
          if (index > 0) const SizedBox(height: MatchSpacing.small),
          Material(
            color: NightMatchColors.raised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              side: BorderSide(
                color: isMine
                    ? NightMatchColors.accent.withValues(alpha: 0.55)
                    : NightMatchColors.faintLine,
              ),
            ),
            child: InkWell(
              onTap: isMine ? () => onPass!(passType) : null,
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.medium,
                    vertical: MatchSpacing.small,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      describePassQuestion(
                        passType,
                        ballName,
                        l10n,
                        passNo: passNo,
                      ),
                      style: context.matchText.label.copyWith(
                        fontSize: 14.5,
                        height: 1.35,
                        color: isMine
                            ? NightMatchColors.ink
                            : NightMatchColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
