import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The middle of every مضروبة screen (artboard `ForgedPlay`): the strip or the verdict on top,
/// then the card, kept short enough to be in view; it scrolls only when a small screen cannot hold it.
class ForgedPlayBody extends StatelessWidget {
  const ForgedPlayBody({required this.top, required this.card, super.key});

  final Widget top;
  final Widget card;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.screenGutter,
      4,
      MatchSpacing.screenGutter,
      0,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        top,
        const SizedBox(height: MatchSpacing.small),
        Expanded(
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                NightMatchColors.ink,
                NightMatchColors.ink,
                NightMatchColors.ink.withValues(alpha: 0),
              ],
              stops: const [0, 0.92, 1],
            ).createShader(bounds),
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.only(
                bottom: MatchSpacing.extraLarge,
              ),
              child: card,
            ),
          ),
        ),
      ],
    ),
  );
}
