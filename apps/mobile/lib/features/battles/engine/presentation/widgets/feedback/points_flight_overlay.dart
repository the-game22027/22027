import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/points_flight_scope.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/points_flight_view.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// Over every game of a battle (games UX pass §10.1): when `round:result` gives a player points,
/// «+N» pops in the middle of the screen in their colour and flies onto their score in the top
/// bar, which counts up when it lands. Mine goes first, the others 250 ms apart. The numbers are
/// the server's. Reduced motion, or a bar that does not show the player: no flight.
class PointsFlightOverlay extends StatefulWidget {
  const PointsFlightOverlay({
    required this.battle,
    required this.child,
    super.key,
  });

  final BattleState battle;
  final Widget child;

  static const flightDuration = Duration(milliseconds: 1400);
  static const gapBetweenPlayers = Duration(milliseconds: 250);

  @override
  State<PointsFlightOverlay> createState() => _PointsFlightOverlayState();
}

class _PointsFlightOverlayState extends State<PointsFlightOverlay>
    with TickerProviderStateMixin {
  final _anchors = PointsFlightAnchors();
  final _stackKey = GlobalKey();
  final _flights = <_Flight>[];
  Map<String, int> _pointsInFlight = const {};
  RoundEnded? _lastRoundSeen;

  @override
  void initState() {
    super.initState();
    // Rounds that ended before this screen opened do not fly.
    _lastRoundSeen = widget.battle.finishedRounds.lastOrNull;
  }

  @override
  void didUpdateWidget(PointsFlightOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final last = widget.battle.finishedRounds.lastOrNull;
    if (last == null || identical(last, _lastRoundSeen)) return;
    _lastRoundSeen = last;
    if (isReducedMotionOn(context)) return;
    final scorers = _orderScorers(last.pointsByParticipant);
    if (scorers.isEmpty) return;
    // Held back in this same build, so the bar never shows the new score before the number.
    _pointsInFlight = {
      ..._pointsInFlight,
      for (final (id, points) in scorers) id: points,
    };
    WidgetsBinding.instance.addPostFrameCallback((_) => _launch(scorers));
  }

  /// Me first, then the others in the order the battle lists them.
  List<(String, int)> _orderScorers(Map<String, int> points) {
    final me = widget.battle.youParticipantId;
    final ids = [me, ...widget.battle.players.map((p) => p.participantId)];
    return [
      for (final id in ids.toSet())
        if ((points[id] ?? 0) > 0) (id, points[id]!),
    ];
  }

  void _launch(List<(String, int)> scorers) {
    final stack = _stackKey.currentContext?.findRenderObject();
    if (!mounted || stack is! RenderBox || !stack.hasSize) {
      setState(() => _pointsInFlight = const {});
      return;
    }
    final centre = stack.size.center(Offset.zero);
    for (final (index, (id, points)) in scorers.indexed) {
      final end = _anchors.findScoreCentreOf(id, stack);
      if (end == null) {
        _land(id);
        continue;
      }
      final isMine = id == widget.battle.youParticipantId;
      final flight = _Flight(
        participantId: id,
        points: points,
        color: isMine ? NightMatchColors.accent : NightMatchColors.rival,
        start: centre.translate(0, isMine ? -40 : 60),
        end: end,
        controller: AnimationController(
          vsync: this,
          duration: PointsFlightOverlay.flightDuration,
        ),
      );
      _flights.add(flight);
      Future<void>.delayed(PointsFlightOverlay.gapBetweenPlayers * index, () {
        if (!mounted) return;
        flight.controller.forward().whenComplete(() => _finish(flight));
      });
    }
    setState(() {});
  }

  void _finish(_Flight flight) {
    if (!mounted) return;
    _flights.remove(flight);
    flight.controller.dispose();
    _land(flight.participantId);
  }

  void _land(String participantId) => setState(
    () => _pointsInFlight = {..._pointsInFlight}..remove(participantId),
  );

  @override
  void dispose() {
    for (final flight in _flights) {
      flight.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PointsFlightScope(
    anchors: _anchors,
    pointsInFlight: _pointsInFlight,
    child: Stack(
      key: _stackKey,
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                for (final flight in _flights)
                  PointsFlightView(
                    key: ObjectKey(flight),
                    progress: flight.controller,
                    points: flight.points,
                    color: flight.color,
                    start: flight.start,
                    end: flight.end,
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Flight {
  _Flight({
    required this.participantId,
    required this.points,
    required this.color,
    required this.start,
    required this.end,
    required this.controller,
  });

  final String participantId;
  final int points;
  final Color color;
  final Offset start;
  final Offset end;
  final AnimationController controller;
}
