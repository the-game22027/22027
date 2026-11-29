import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/core/models/public_user.dart';

part 'connected_user.freezed.dart';

/// A friend or a blocked player; [since] is when the friendship or the block started.
@freezed
abstract class ConnectedUser with _$ConnectedUser {
  const factory ConnectedUser({
    required PublicUser user,
    required DateTime since,
  }) = _ConnectedUser;
}
