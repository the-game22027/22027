import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Where each player's score sits in the top bar, so a flight of points knows where to land
/// (games UX pass §10.1).
class PointsFlightAnchors {
  final _scoreContexts = <String, BuildContext>{};

  void register(String participantId, BuildContext context) =>
      _scoreContexts[participantId] = context;

  void unregister(String participantId, BuildContext context) {
    if (identical(_scoreContexts[participantId], context)) {
      _scoreContexts.remove(participantId);
    }
  }

  /// The centre of [participantId]'s score inside [ancestor], or null when no bar shows it.
  Offset? findScoreCentreOf(String participantId, RenderBox ancestor) {
    final context = _scoreContexts[participantId];
    final box = context != null && context.mounted
        ? context.findRenderObject()
        : null;
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(box.size.center(Offset.zero), ancestor: ancestor);
  }
}

/// Shares the flights of points with the top bar: where to land, and how many points of each
/// score are still in the air. The bar shows the server's score minus those, so it counts up
/// when they land.
class PointsFlightScope extends InheritedWidget {
  const PointsFlightScope({
    required this.anchors,
    required this.pointsInFlight,
    required super.child,
    super.key,
  });

  final PointsFlightAnchors anchors;
  final Map<String, int> pointsInFlight;

  /// The score the bar shows for [participantId]: [serverScore] minus its points still flying.
  static int findShownScore(
    BuildContext context,
    String participantId,
    int serverScore,
  ) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<PointsFlightScope>();
    return serverScore - (scope?.pointsInFlight[participantId] ?? 0);
  }

  @override
  bool updateShouldNotify(PointsFlightScope oldWidget) =>
      oldWidget.anchors != anchors ||
      !mapEquals(oldWidget.pointsInFlight, pointsInFlight);
}

/// Marks [child] as [participantId]'s score: the place their points fly to.
class PointsFlightAnchor extends StatefulWidget {
  const PointsFlightAnchor({
    required this.participantId,
    required this.child,
    super.key,
  });

  final String participantId;
  final Widget child;

  @override
  State<PointsFlightAnchor> createState() => _PointsFlightAnchorState();
}

class _PointsFlightAnchorState extends State<PointsFlightAnchor> {
  PointsFlightAnchors? _anchors;

  @override
  void dispose() {
    _anchors?.unregister(widget.participantId, context);
    super.dispose();
  }

  @override
  void didUpdateWidget(PointsFlightAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.participantId != widget.participantId) {
      _anchors?.unregister(oldWidget.participantId, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Read without depending on the scope: a flight landing must not rebuild the anchor.
    _anchors = context
        .getInheritedWidgetOfExactType<PointsFlightScope>()
        ?.anchors;
    _anchors?.register(widget.participantId, context);
    return widget.child;
  }
}
