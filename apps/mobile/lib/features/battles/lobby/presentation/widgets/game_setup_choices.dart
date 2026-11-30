import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';

/// A bold section title of the game setup.
class GameSetupTitle extends StatelessWidget {
  const GameSetupTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.matchText.label.copyWith(fontSize: 15));
}
