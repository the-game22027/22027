import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/core/models/stored_session.dart';

part 'signed_in_account.freezed.dart';

/// The result of a sign-in, before the app decides to keep it.
///
/// Deletion re-authentication compares [userId] with the current player before storing
/// [session]: signing in as someone else must never delete their account (ADR-0017 §6).
@freezed
abstract class SignedInAccount with _$SignedInAccount {
  const factory SignedInAccount({
    required StoredSession session,
    required String userId,
    required String profileLocale,

    /// True when this sign-in created the account: its [profileLocale] is then the server's
    /// default, not a language the player chose.
    required bool isNewUser,

    /// Only from a password sign-in, when this device had no valid one: keep it for the next
    /// sign-in with this username (ADR-0031).
    String? knownDeviceToken,
  }) = _SignedInAccount;
}
