import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';

/// The title of a tab (الماتشات, الترتيب, الشلة, اكتشف): the one place that decides how far it
/// sits under the top bar, so it never jumps when the player changes tabs (PO, 2026-12-05).
/// The row is always one touch target tall, with or without a [trailing] control.
class TabTitle extends StatelessWidget {
  const TabTitle({required this.title, this.trailing, super.key});

  final String title;
  final Widget? trailing;

  /// The gap between the top bar and the title row.
  static const gapUnderTopBar = MatchSpacing.medium;

  /// The top padding of a tab's scroll view; the shell's top padding is the top bar.
  static double topPaddingOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + gapUnderTopBar;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            softWrap: false,
            style: context.matchText.pageTitle,
          ),
        ),
        if (trailing case final control?) ...[
          const SizedBox(width: MatchSpacing.small),
          control,
        ],
      ],
    ),
  );
}
