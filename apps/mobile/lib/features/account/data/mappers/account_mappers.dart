import 'package:api_client/api_client.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/stored_session.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/models/player_session.dart';
import 'package:the_game/features/account/domain/models/signed_in_account.dart';

StoredSession convertAuthTokensToStoredSession(AuthTokensDto tokens) {
  final expiresAt = DateTime.tryParse(tokens.accessTokenExpiresAt);
  if (expiresAt == null) {
    throw UnexpectedResponseError(
      'accessTokenExpiresAt is not ISO-8601: ${tokens.accessTokenExpiresAt}',
    );
  }
  return StoredSession(
    accessToken: tokens.accessToken,
    accessTokenExpiresAt: expiresAt,
    refreshToken: tokens.refreshToken,
    needsProfileSetup: tokens.user.needsProfileSetup,
  );
}

SignedInAccount convertAuthTokensToSignedInAccount(AuthTokensDto tokens) =>
    SignedInAccount(
      session: convertAuthTokensToStoredSession(tokens),
      userId: tokens.user.id,
      profileLocale: tokens.user.locale,
      isNewUser: tokens.isNewUser,
      knownDeviceToken: tokens.knownDeviceToken,
    );

PlayerAccountProfile convertMeToProfile(MeDto me) => PlayerAccountProfile(
  userId: me.id,
  displayName: me.displayName,
  username: me.username,
  locale: me.locale,
  avatarUrl: me.avatarUrl,
  favouriteTeamId: me.favouriteTeamId,
  linkedIdentities: [
    for (final identity in me.identities)
      LinkedIdentity(
        id: identity.id,
        provider: switch (identity.provider) {
          IdentityDtoProviderEnum.GOOGLE => SignInProvider.google,
          IdentityDtoProviderEnum.FACEBOOK => SignInProvider.facebook,
          IdentityDtoProviderEnum.X => SignInProvider.x,
          IdentityDtoProviderEnum.unknownDefaultOpenApi =>
            SignInProvider.unknown,
        },
        label: identity.label,
      ),
  ],
  predictionVisibility: me.privacy.predictionVisibility,
);

PlayerSession convertSessionInfo(SessionInfoDto session) => PlayerSession(
  id: session.id,
  deviceName: session.deviceName,
  platform: session.platform,
  lastUsedAt: DateTime.tryParse(session.lastUsedAt),
  isThisDevice: session.current,
);

UpdateMeDto convertProfileChangesToRequest(ProfileChanges changes) =>
    _UpdateMeRequest(
      displayName: changes.displayName,
      username: changes.username,
      locale: switch (changes.locale) {
        final code? => UpdateMeDtoLocaleEnum.values.firstWhere(
          (value) => value.value == code,
        ),
        null => null,
      },
      avatarUrl: changes.avatarUrl,
      favouriteTeamId: changes.favouriteTeamId,
      fieldsToClear: {
        if (changes.removeAvatar) 'avatarUrl',
        if (changes.removeFavouriteTeam) 'favouriteTeamId',
      },
    );

/// The generated DTO leaves out null fields, but the API clears `username`, `avatarUrl` and
/// `favouriteTeamId` only when it receives an explicit `null` (API §6.2). The generated client
/// calls `toJson()` itself, so overriding it here sends the nulls without editing generated
/// code.
class _UpdateMeRequest extends UpdateMeDto {
  _UpdateMeRequest({
    super.displayName,
    super.username,
    super.locale,
    super.avatarUrl,
    super.favouriteTeamId,
    required this.fieldsToClear,
  });

  final Set<String> fieldsToClear;

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    for (final field in fieldsToClear) field: null,
  };
}
