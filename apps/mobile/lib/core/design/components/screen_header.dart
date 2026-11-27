import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The top of a pushed screen (artboard `ScreenHeader`): a round back button, the title, and an
/// optional text action at the end ("اقفل الأوضة", "الإعدادات").
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    required this.title,
    this.onBack,
    this.action,
    super.key,
  });

  final String title;

  /// Defaults to going back one screen.
  final VoidCallback? onBack;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.small,
        ),
        child: Row(
          children: [
            Material(
              color: NightMatchColors.raised,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                constraints: const BoxConstraints.tightFor(
                  width: MatchSizes.touchTarget,
                  height: MatchSizes.touchTarget,
                ),
                icon: Icon(
                  isRightToLeft ? Icons.chevron_right : Icons.chevron_left,
                  color: NightMatchColors.ink,
                ),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: Text(
                title,
                style: context.matchText.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
