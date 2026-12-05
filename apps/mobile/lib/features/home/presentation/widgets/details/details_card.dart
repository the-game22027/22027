import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';

/// A details section: a solid card with its title, an optional trailing badge, and an optional
/// full-width inline subtitle directly below the title (never squeezed into a narrow column).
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
        if (trailing == null && caption != null) ...[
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
