import 'package:flutter/material.dart';

/// Top breathing room above screen content when no status bar inset is present.
const floodlightBandHeight = 24.0;

/// Pads [child] below the system status bar with clean breathing room.
class FloodlightSafeArea extends StatelessWidget {
  const FloodlightSafeArea({required this.child, super.key});

  final Widget child;

  /// The padding from the top edge of the screen to the first content.
  static double topPaddingOf(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    return statusBar + 12 > floodlightBandHeight
        ? statusBar + 12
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
