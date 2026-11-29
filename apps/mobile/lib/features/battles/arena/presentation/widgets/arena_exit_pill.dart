import 'package:flutter/material.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The way out of an arena screen, a text pill under the floodlights (artboards `PlayHomeNext`,
/// `ArenaSearching`). On the play home it is translucent over the tunnel with a chevron that points
/// down (the arena slides down to close); while searching it is a solid pill with the back chevron.
class ArenaExitPill extends StatelessWidget {
  const ArenaExitPill.overWorld({
    required this.label,
    required this.onPressed,
    super.key,
  }) : icon = AppIcons.chevronDownHeavy,
       isOverWorld = true;

  /// A back pill over a game's world: translucent like [ArenaExitPill.overWorld], with the back
  /// chevron of a pushed screen.
  const ArenaExitPill.overWorldBack({
    required this.label,
    required this.onPressed,
    super.key,
  }) : icon = AppIcons.chevronStart,
       isOverWorld = true;

  const ArenaExitPill.solid({
    required this.label,
    required this.onPressed,
    super.key,
  }) : icon = AppIcons.chevronStart,
       isOverWorld = false;

  final String label;
  final VoidCallback onPressed;
  final AppIcons icon;
  final bool isOverWorld;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      this.label,
      style: context.matchText.label.copyWith(
        fontSize: isOverWorld ? 14 : 13,
        fontWeight: isOverWorld ? FontWeight.w600 : FontWeight.w500,
      ),
    );
    return Semantics(
      button: true,
      label: this.label,
      excludeSemantics: true,
      child: Material(
        color: isOverWorld
            ? NightMatchColors.pitchNight.withValues(alpha: 0.72)
            : NightMatchColors.raised,
        shape: StadiumBorder(
          side: isOverWorld
              ? const BorderSide(color: NightMatchColors.line)
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                isOverWorld ? 12 : 14,
                8,
                isOverWorld ? 16 : 14,
                8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(icon, size: 18, color: NightMatchColors.ink),
                  SizedBox(width: isOverWorld ? 8 : 6),
                  label,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
