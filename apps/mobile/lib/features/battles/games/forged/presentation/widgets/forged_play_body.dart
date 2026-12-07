import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';

/// The middle of every مضروبة screen (artboard `ForgedPlay`): the strip or the verdict on top,
/// then the card, sized to the screen so it is all in view; it scrolls only when a small screen cannot hold it.
class ForgedPlayBody extends StatelessWidget {
  const ForgedPlayBody({
    required this.top,
    required this.cardBuilder,
    super.key,
  });

  final Widget top;

  /// Builds the card for the viewport's height, so the pitch can grow into the room there is.
  final Widget Function(double viewportHeight) cardBuilder;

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
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsetsDirectional.only(
                bottom: MatchSpacing.small,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: cardBuilder(box.maxHeight),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
