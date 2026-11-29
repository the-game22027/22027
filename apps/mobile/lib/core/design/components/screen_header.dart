import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';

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
    // Starts under the floodlight band, so the title and its action never cover a lamp.
    return Padding(
      padding: EdgeInsets.only(top: FloodlightSafeArea.topPaddingOf(context)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          0,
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
                style: context.matchText.pageTitle,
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
