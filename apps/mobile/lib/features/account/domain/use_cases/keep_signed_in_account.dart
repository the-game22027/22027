import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/models/signed_in_account.dart';
import 'package:the_game/features/account/domain/ports/app_language_setting.dart';
import 'package:the_game/features/account/domain/ports/local_session.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';

/// Keeps a new sign-in and lines up the app language with the profile `locale` (DEC-63),
/// then stores the session (the router then leaves the sign-in screen).
///
/// - Existing account, device where the player never chose a language: adopts the profile's
///   one. This comes before the session: while still signed out, the change is not sent back
///   to the profile by `profileLocaleSyncProvider`.
/// - New account: its `locale` is only the server's default, so the app language wins and is
///   sent to the profile instead.
class KeepSignedInAccount {
  const KeepSignedInAccount({
    required LocalSession session,
    required AppLanguageSetting language,
    required ProfileRepository profiles,
  }) : _session = session,
       _language = language,
       _profiles = profiles;

  final LocalSession _session;
  final AppLanguageSetting _language;
  final ProfileRepository _profiles;

  Future<void> call(SignedInAccount account) async {
    // TODO(DEC-63): app language vs profile locale; recommended default implemented here and
    // in profile_locale_sync.dart.
    if (!account.isNewUser && !_language.hasSavedLanguage) {
      await _language.adoptLanguage(account.profileLocale);
    }
    await _session.start(account.session);
    if (account.isNewUser) await _sendAppLanguageToNewProfile(account);
  }

  /// Best effort: offline, the profile keeps the server default until the next language change.
  Future<void> _sendAppLanguageToNewProfile(SignedInAccount account) async {
    final appLanguageCode = _language.currentLanguageCode;
    if (appLanguageCode == account.profileLocale) return;
    try {
      await _profiles.updatePlayerAccountProfile(
        ProfileChanges(locale: appLanguageCode),
      );
    } on AppError {
      // The sign-in itself succeeded; nothing to show.
    }
  }
}
