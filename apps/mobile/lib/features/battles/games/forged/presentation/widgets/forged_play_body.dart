import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';

/// The middle of every مضروبة screen (artboard `ForgedPlay`): the strip or the verdict on top,
/// then the card, filling the rest of the screen: the whole card is always in view, nothing scrolls.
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
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: MatchSpacing.small,
            ),
            child: card,
          ),
        ),
      ],
    ),
  );
}
