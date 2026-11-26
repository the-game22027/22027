import 'package:freezed_annotation/freezed_annotation.dart';

part 'player_session.freezed.dart';

/// One signed-in device (`SessionInfo`, API §5).
@freezed
abstract class PlayerSession with _$PlayerSession {
  const factory PlayerSession({
    required String id,
    required String? deviceName,
    required String? platform,

    /// Null when the server sends a date the app cannot read; the row still shows.
    required DateTime? lastUsedAt,
    required bool isThisDevice,
  }) = _PlayerSession;
}
