import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

class NavPlayButton extends StatelessWidget {
  /// The button's diameter.
  static const size = 48.0;

  const NavPlayButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onPressed,
      child: Column(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: NightMatchColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.line, width: 1.5),
            ),
            child: const AppIcon(
              AppIcons.ball,
              size: 26,
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The title under the play button, like the other tabs' titles, in the unselected colour.
class NavPlayLabel extends StatelessWidget {
  const NavPlayLabel({
    super.key,
    required this.label,
    required this.onTap,
    this.showLabel = true,
  });

  final String label;
  final VoidCallback onTap;

  /// False when the bar is shrunk to its icons.
  final bool showLabel;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 10),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: showLabel ? 1 : 0,
              child: Text(
                label,
                style: context.matchText.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: NightMatchColors.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
