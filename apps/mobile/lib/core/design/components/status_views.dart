/// The states every screen shares (artboard `OfflineStates`): no network and loading. The
/// server problem and the empty state are in `message_cards.dart`. Callers pass localized text.
library;

import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A strip at the top while the device is offline; the app keeps trying.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.screenGutter,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.warningStrip,
        border: Border(
          bottom: BorderSide(
            color: NightMatchColors.accent.withValues(alpha: 0.35),
          ),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: NightMatchColors.accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: context.matchText.label.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Grey placeholder cards while a list loads.
class LoadingCards extends StatelessWidget {
  const LoadingCards({this.count = 2, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
    // A list that does not scroll: in a short space the extra cards are clipped, not overflowed.
    child: ListView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var index = 0; index < count; index++) ...[
          if (index > 0) const SizedBox(height: 10),
          const SolidCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Bar(widthFactor: 0.4, height: 12),
                _Bar(widthFactor: 0.75, height: 16),
                _Bar(widthFactor: 0.55, height: 12),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(vertical: 5),
    child: FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: NightMatchColors.raised,
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
    ),
  );
}
