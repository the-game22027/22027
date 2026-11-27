import 'package:freezed_annotation/freezed_annotation.dart';

part 'player_profile.freezed.dart';

/// What the home screen shows about the signed-in player.
@freezed
abstract class PlayerProfile with _$PlayerProfile {
  const factory PlayerProfile({
    required String displayName,
    required String locale,
  }) = _PlayerProfile;
}
