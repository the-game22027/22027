import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/leagues/league_logos.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// A competition's real logo, in its own colours, fitted in a [size] square.
///
/// An unknown [slug], or a known one whose asset cannot be loaded, shows the muted ball instead
/// so a card is never empty when the server adds a topic this app version does not know.
class LeagueLogo extends StatelessWidget {
  const LeagueLogo({required this.slug, this.size = 24, super.key});

  final String slug;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!knownLeagueSlugs.contains(slug)) return _fallbackBall(this);
    return SizedBox.square(
      dimension: size,
      child: VectorGraphic(
        loader: AssetBytesLoader(leagueLogoAssetPath(slug)),
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => _fallbackBall(this),
      ),
    );
  }
}

Widget _fallbackBall(LeagueLogo logo) =>
    AppIcon(AppIcons.ball, size: logo.size, color: NightMatchColors.muted);
