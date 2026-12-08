import 'package:flutter/material.dart';

/// Top of the content on a screen with floodlights: the lamps are drawn at y 58 to 64 of the
/// artboard, and nothing may cover them (PO, 2026-11-29). Content starts below this line.
const floodlightBandHeight = 78.0;

/// Pads [child] so it starts under the floodlight band (and under the status bar on a phone
/// with a tall notch). Use it for anything near the top of a screen: back buttons, titles.
class FloodlightSafeArea extends StatelessWidget {
  const FloodlightSafeArea({required this.child, super.key});

  final Widget child;

  /// The padding from the top edge of the screen to the first content.
  static double topPaddingOf(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    return statusBar + 31 > floodlightBandHeight
        ? statusBar + 31
        : floodlightBandHeight;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: topPaddingOf(context)),
    child: child,
  );
}

/// A full screen on its world (`TEAM-RULES` §3): the [world] fills the screen and **never moves**
/// when the keyboard opens; only [body] rises with the keyboard. The body starts under the
/// floodlight band unless [reservesFloodlightBand] is off (the top bar of a tab already does).
class WorldScaffold extends StatelessWidget {
  const WorldScaffold({
    required this.world,
    required this.body,
    this.reservesFloodlightBand = true,
    this.bottomBar,
    super.key,
  });

  /// A world widget without a child, for example `PitchWorld(presence: WorldPresence.faint)`.
  final Widget world;
  final Widget body;
  final bool reservesFloodlightBand;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final content = reservesFloodlightBand
        ? FloodlightSafeArea(child: body)
        : body;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(child: world),
          Padding(
            padding: EdgeInsets.only(bottom: keyboard),
            child: MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: content,
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// For a screen whose world is inside its body: turn off the Scaffold's resize
/// (`resizeToAvoidBottomInset: false`) and wrap the content in this, so only the content rises
/// with the keyboard and the world stays still (PO, 2026-11-29).
class KeyboardInsetPadding extends StatelessWidget {
  const KeyboardInsetPadding({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: child,
  );
}
