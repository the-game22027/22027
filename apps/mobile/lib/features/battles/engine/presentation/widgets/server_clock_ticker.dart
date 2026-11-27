import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// Rebuilds [builder] every [interval] with the server's time now, so countdowns follow the
/// server clock, never the device's (CLAUDE.md §2.6).
class ServerClockTicker extends ConsumerStatefulWidget {
  const ServerClockTicker({
    required this.builder,
    this.interval = const Duration(milliseconds: 250),
    super.key,
  });

  final Widget Function(BuildContext context, DateTime serverNow) builder;
  final Duration interval;

  @override
  ConsumerState<ServerClockTicker> createState() => _ServerClockTickerState();
}

class _ServerClockTickerState extends ConsumerState<ServerClockTicker> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = ref.watch(
      battleSessionProvider.select((session) => session.clock),
    );
    final deviceNow = ref.watch(deviceClockProvider)();
    return widget.builder(
      context,
      clock.convertDeviceTimeToServerTime(deviceNow),
    );
  }
}

/// Whole seconds left until [deadline], never negative, rounded up (a timer shows 1 until 0).
int countSecondsLeft(DateTime deadline, DateTime serverNow) {
  final left = deadline.difference(serverNow);
  if (left <= Duration.zero) return 0;
  return (left.inMilliseconds / 1000).ceil();
}

/// `00:14` for a timer.
String formatClock(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
