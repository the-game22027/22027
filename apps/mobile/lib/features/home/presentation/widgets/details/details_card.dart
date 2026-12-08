import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';

/// Every section of the details screen: one solid card, the title on the first line with an
/// optional badge at its end, the caption under it at full width, then the content. Nothing is
/// ever cut: long text wraps.
class DetailsCard extends StatelessWidget {
  const DetailsCard({
    required this.title,
    required this.child,
    this.caption,
    this.trailing,
    this.isHighlighted = false,
    super.key,
  });

  final String title;
  final String? caption;

  /// Placed at the end of the title line (e.g. a status pill).
  final Widget? trailing;
  final Widget child;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) => SolidCard(
    isHighlighted: isHighlighted,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.matchText.title.copyWith(fontSize: 17),
                ),
              ),
            ),
            if (trailing case final widget?) ...[
              const SizedBox(width: MatchSpacing.small),
              widget,
            ],
          ],
        ),
        if (caption != null) ...[
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            caption!,
            style: context.matchText.caption.copyWith(fontSize: 12.5),
          ),
        ],
        const SizedBox(height: MatchSpacing.medium),
        child,
      ],
    ),
  );
}
