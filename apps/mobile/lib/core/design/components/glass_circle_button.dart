import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';

/// A round glass button holding one letter (artboard `LangButton`): the size of the app's round
/// icon buttons, with the lit corners of [GlassEdge].
class GlassCircleButton extends StatelessWidget {
  const GlassCircleButton({
    required this.letter,
    required this.semanticsLabel,
    required this.onPressed,
    super.key,
  });

  final String letter;
  final String semanticsLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticsLabel,
    excludeSemantics: true,
    onTap: onPressed,
    child: SizedBox.square(
      dimension: MatchSizes.touchTarget,
      child: GlassEdge(
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onPressed,
            containedInkWell: true,
            customBorder: const CircleBorder(),
            highlightShape: BoxShape.circle,
            child: Center(
              child: Text(
                letter,
                style: context.matchText.button.copyWith(
                  fontSize: 17,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
