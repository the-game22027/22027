/// Messages in place of content (artboard `OfflineStates`): a server problem with a retry, and
/// nothing to show yet. Callers pass the localized text.
library;

import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A card that says something failed and offers to try again: a red card, the referee's way.
class ErrorCard extends StatelessWidget {
  const ErrorCard({
    required this.title,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SolidCard(
    child: Column(
      children: [
        Transform.rotate(
          angle: -0.14,
          child: Container(
            width: 40,
            height: 56,
            decoration: BoxDecoration(
              color: NightMatchColors.wrong,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: MatchSpacing.medium),
        Text(
          title,
          style: context.matchText.label.copyWith(fontSize: 17),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: MatchSpacing.small),
        Text(
          message,
          style: context.matchText.caption.copyWith(fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: MatchSpacing.medium),
        AccentButton(label: retryLabel, onPressed: onRetry),
      ],
    ),
  );
}

/// Nothing to show yet, with what to do about it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(vertical: MatchSpacing.huge),
    child: Column(
      children: [
        Text(
          title,
          style: context.matchText.title,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: MatchSpacing.small),
        Text(
          message,
          style: context.matchText.body.copyWith(color: NightMatchColors.muted),
          textAlign: TextAlign.center,
        ),
        if (action != null) ...[
          const SizedBox(height: MatchSpacing.large),
          action!,
        ],
      ],
    ),
  );
}
