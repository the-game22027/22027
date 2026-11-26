import 'package:the_game/features/account/domain/models/player_account_profile.dart';

/// The signed-in player's own profile (API §6.2). Failures are `AppError`s.
abstract interface class ProfileRepository {
  /// `GET /v1/me`
  Future<PlayerAccountProfile> fetchPlayerAccountProfile();

  /// `PATCH /v1/me` with only the given [changes]. Returns the profile as the server saved it.
  Future<PlayerAccountProfile> updatePlayerAccountProfile(
    ProfileChanges changes,
  );

  /// `DELETE /v1/me` → `202`: the server signs out every device and deletes the account after
  /// a grace period, unless the player signs in again. `403 RECENT_SIGN_IN_REQUIRED` when the
  /// last real sign-in is too old (DEC-50).
  Future<void> requestAccountDeletion();
}
