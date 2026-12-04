import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';

/// A details section: a solid card with its title and an optional caption on the same line.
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

  /// Replaces [caption] on the title line (a pill, a button).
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
              flex: 3,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.matchText.title.copyWith(fontSize: 17),
                ),
              ),
            ),
            if (trailing case final widget?)
              widget
            else if (caption case final text?) ...[
              const SizedBox(width: MatchSpacing.small),
              Flexible(
                flex: 2,
                child: Text(
                  text,
                  textAlign: TextAlign.end,
                  style: context.matchText.caption.copyWith(fontSize: 12),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: MatchSpacing.medium),
        child,
      ],
    ),
  );
}
