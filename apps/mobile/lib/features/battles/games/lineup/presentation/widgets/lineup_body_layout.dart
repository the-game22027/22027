import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_card.dart';

/// The body of a live lineup round: the match header, the pitch and the shown names with the feed,
/// all on one screen. The pitch takes whatever height is left, so a phone needs no scrolling; only
/// when the room is too small for a readable formation (the keyboard is up on a small phone)
/// does the page scroll, with a pitch of its normal size.
class LineupBodyLayout extends StatelessWidget {
  const LineupBodyLayout({
    required this.header,
    required this.pitchBuilder,
    required this.footer,
    super.key,
  });

  final Widget header;

  /// Builds the pitch card at a height, null meaning "fill the room".
  final Widget Function(double? height) pitchBuilder;
  final Widget footer;

  /// What the header and the footer take, so the pitch's share is what the body has over this.
  static const _chromeHeight = 290.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const padding = EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.screenGutter,
        MatchSpacing.small,
        MatchSpacing.screenGutter,
        MatchSpacing.small,
      );
      final fitsWithoutScrolling =
          constraints.maxHeight - _chromeHeight >= LineupPitchCard.minHeight;
      if (fitsWithoutScrolling) {
        return Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: MatchSpacing.small),
              Expanded(child: pitchBuilder(null)),
              const SizedBox(height: MatchSpacing.small),
              footer,
            ],
          ),
        );
      }
      return SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: MatchSpacing.small),
            pitchBuilder(324),
            const SizedBox(height: MatchSpacing.small),
            footer,
          ],
        ),
      );
    },
  );
}
