import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/server_clock.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/session_command_sending.dart';

/// `time:sync` several times; the fastest round trip sets the clock (`WEBSOCKET.md` §5).
mixin ServerClockSync on Notifier<BattleSessionState>, SessionCommandSending {
  static const _clockSampleCount = 5;

  Future<void> synchronizeServerClock() async {
    final readDeviceTime = ref.read(deviceClockProvider);
    final samples = <TimeSyncSample>[];
    for (var attempt = 0; attempt < _clockSampleCount; attempt++) {
      final sentAt = readDeviceTime();
      final result = await socketConnection.sendCommand('time:sync', {
        't0': sentAt.millisecondsSinceEpoch,
      });
      final receivedAt = readDeviceTime();
      if (result case BattleCommandAccepted(:final ack)) {
        final serverTime = DateTime.tryParse(
          ack['serverTime'] as String? ?? '',
        );
        if (serverTime != null) {
          samples.add(
            TimeSyncSample(
              sentAt: sentAt,
              receivedAt: receivedAt,
              serverTime: serverTime,
            ),
          );
        }
      }
    }
    if (samples.isNotEmpty && ref.mounted) {
      state = state.copyWith(
        clock: ServerClock(estimateServerClockOffset(samples)),
      );
    }
  }
}
