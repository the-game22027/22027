import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/match_details_world_painter.dart';

/// How bright the match details world is: before kickoff, while the match is live (lights up),
/// and after the final whistle (lights dimmed).
enum MatchDetailsWorldMode { beforeKickoff, live, finished }

/// The stadium behind the match details screen (`MidMatchDetailsWorld.dc.html`): a curved stand,
/// two light beams in the teams' colours (home from the right, away from the left, as the cards put
/// the home team on the right) and the pitch fading into the night. Drawn in a 390 × 844 space.
class MatchDetailsWorld extends StatelessWidget {
  const MatchDetailsWorld({
    required this.mode,
    this.homeColor = NightMatchColors.accent,
    this.awayColor = NightMatchColors.rival,
    super.key,
  });

  final MatchDetailsWorldMode mode;
  final Color homeColor;
  final Color awayColor;

  @override
  Widget build(BuildContext context) {
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    return ExcludeSemantics(
      child: CustomPaint(
        // The beam on the right lights the team shown on the right: home in Arabic, away in English.
        painter: MatchDetailsWorldPainter(
          mode: mode,
          rightBeamColor: isRightToLeft ? homeColor : awayColor,
          leftBeamColor: isRightToLeft ? awayColor : homeColor,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
