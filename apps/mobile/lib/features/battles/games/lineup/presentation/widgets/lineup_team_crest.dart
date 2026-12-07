import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A team's crest on a disc. The server does not send crests for `LINEUP` yet, so the disc shows
/// the team's short code; the highlighted one (the team you write) has an accent ring.
class LineupTeamCrest extends StatelessWidget {
  const LineupTeamCrest({
    required this.name,
    required this.size,
    required this.color,
    this.isLit = false,
    this.imageUrl,
    super.key,
  });

  final String name;
  final double size;
  final Color color;
  final bool isLit;

  /// Null until the server sends it (see `parseLineupTitle`).
  final String? imageUrl;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: isLit ? color : NightMatchColors.line,
        width: isLit ? 2 : 1,
      ),
      boxShadow: isLit
          ? [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 10)]
          : null,
    ),
    child: NetworkCrest(
      code: findLineupTeamCode(name),
      imageUrl: imageUrl,
      size: size,
      codeColor: color,
    ),
  );
}

/// The first three letters of a team's name, as the crest's stand-in.
String findLineupTeamCode(String name) =>
    name.trim().characters.take(3).toString().toUpperCase();
