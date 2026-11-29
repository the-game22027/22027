import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// One icon of the app, drawn from its compiled SVG (never a Material icon, ADR-0030).
///
/// The colour paints the whole icon, as `currentColor` does on the canvas; without [color] the
/// ambient [IconTheme] decides. An icon that points along the reading direction (a back chevron)
/// is mirrored in left-to-right, because the canvas draws it for right-to-left.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    this.size = 24,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final AppIcons icon;
  final double size;
  final Color? color;

  /// Read out by a screen reader; leave null for a decorative icon.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final paint = color ?? IconTheme.of(context).color ?? NightMatchColors.ink;
    // A square box, so an icon whose drawing is not square (a wide arrow) still takes `size`.
    final graphic = SizedBox.square(
      dimension: size,
      child: VectorGraphic(
        loader: AssetBytesLoader(icon.assetPath),
        colorFilter: ColorFilter.mode(paint, BlendMode.srcIn),
        semanticsLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      ),
    );
    final mustMirror =
        icon.isDirectional && Directionality.of(context) == TextDirection.ltr;
    return mustMirror ? Transform.flip(flipX: true, child: graphic) : graphic;
  }
}
