import 'package:freezed_annotation/freezed_annotation.dart';

part 'player_account_profile.freezed.dart';

/// The signed-in player's own profile: `Me` (API §5).
@freezed
abstract class PlayerAccountProfile with _$PlayerAccountProfile {
  const factory PlayerAccountProfile({
    required String userId,
    required String displayName,
    required String? username,
    required String locale,
    String? avatarUrl,
    String? favouriteTeamId,

    /// The sign-in providers linked to this account; read only until identity linking ships.
    @Default(<LinkedIdentity>[]) List<LinkedIdentity> linkedIdentities,

    /// Read only in v1.0 (DEC-21: friends after kickoff); `null` = the server default.
    String? predictionVisibility,
  }) = _PlayerAccountProfile;
}

enum SignInProvider { google, facebook, x, unknown }

@freezed
abstract class LinkedIdentity with _$LinkedIdentity {
  const factory LinkedIdentity({
    required String id,
    required SignInProvider provider,

    /// What the provider shows for the account, for example an email address.
    required String label,
  }) = _LinkedIdentity;
}

/// The fields of a profile save (`PATCH /v1/me`). A null field stays unchanged on the server;
/// the `remove…` flags clear the field (API §6.2).
@freezed
abstract class ProfileChanges with _$ProfileChanges {
  const factory ProfileChanges({
    String? displayName,
    String? username,
    @Default(false) bool removeUsername,
    String? locale,
    String? avatarUrl,
    @Default(false) bool removeAvatar,
    String? favouriteTeamId,
    @Default(false) bool removeFavouriteTeam,
  }) = _ProfileChanges;
}
