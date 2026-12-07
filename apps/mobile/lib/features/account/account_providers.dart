/// The account composition root: which services, repositories and ports the app uses, and the
/// use cases built from them. Tests override the repository and gateway providers with fakes.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/core/session/player_profile_revision.dart';
import 'package:the_game/features/account/data/repositories/api_access_token_refresher.dart';
import 'package:the_game/features/account/data/repositories/api_auth_repository.dart';
import 'package:the_game/features/account/data/repositories/api_profile_repository.dart';
import 'package:the_game/features/account/data/repositories/api_sessions_repository.dart';
import 'package:the_game/features/account/data/services/app_language_controller_setting.dart';
import 'package:the_game/features/account/data/services/auth_service.dart';
import 'package:the_game/features/account/data/services/me_service.dart';
import 'package:the_game/features/account/data/services/plugin_avatar_image_picker.dart';
import 'package:the_game/features/account/data/services/plugin_google_identity_gateway.dart';
import 'package:the_game/features/account/data/services/secure_known_device_tokens.dart';
import 'package:the_game/features/account/data/services/session_controller_local_session.dart';
import 'package:the_game/features/account/data/services/sessions_service.dart';
import 'package:the_game/features/account/domain/ports/app_language_setting.dart';
import 'package:the_game/features/account/domain/ports/avatar_image_picker.dart';
import 'package:the_game/features/account/domain/ports/google_identity_gateway.dart';
import 'package:the_game/features/account/domain/ports/known_device_tokens.dart';
import 'package:the_game/features/account/domain/ports/local_session.dart';
import 'package:the_game/features/account/domain/repositories/auth_repository.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import 'package:the_game/features/account/domain/repositories/sessions_repository.dart';
import 'package:the_game/features/account/domain/use_cases/keep_signed_in_account.dart';
import 'package:the_game/features/account/domain/use_cases/request_account_deletion.dart';
import 'package:the_game/features/account/domain/use_cases/sign_in_with_password.dart';
import 'package:the_game/features/account/domain/use_cases/sign_out_of_this_device.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ApiAuthRepository(
    AuthService(devApi: apiClient.getDevApi(), authApi: apiClient.getAuthApi()),
  );
});

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(
    MeService(ref.watch(apiClientProvider).getMeApi()),
    onProfileChanged: () =>
        ref.read(playerProfileRevisionProvider.notifier).recordProfileChange(),
  ),
);

final sessionsRepositoryProvider = Provider<SessionsRepository>(
  (ref) => ApiSessionsRepository(
    SessionsService(
      authApi: ref.watch(apiClientProvider).getAuthApi(),
      authApiWithoutAuth: ref.watch(apiClientWithoutAuthProvider).getAuthApi(),
    ),
  ),
);

/// `POST /v1/auth/refresh` for the auth interceptor in `core/network` (set up in `main.dart`).
final apiAccessTokenRefresherProvider = Provider<ApiAccessTokenRefresher>(
  (ref) => ApiAccessTokenRefresher(
    ref.watch(apiClientWithoutAuthProvider).getAuthApi(),
  ),
);

final googleIdentityGatewayProvider = Provider<GoogleIdentityGateway>(
  (ref) => PluginGoogleIdentityGateway(
    serverClientId: ref.watch(appConfigProvider).googleServerClientId,
  ),
);

final avatarImagePickerProvider = Provider<AvatarImagePicker>(
  (ref) => PluginAvatarImagePicker(),
);

final localSessionProvider = Provider<LocalSession>(
  SessionControllerLocalSession.new,
);

final appLanguageSettingProvider = Provider<AppLanguageSetting>(
  AppLanguageControllerSetting.new,
);

final keepSignedInAccountProvider = Provider<KeepSignedInAccount>(
  (ref) => KeepSignedInAccount(
    session: ref.watch(localSessionProvider),
    language: ref.watch(appLanguageSettingProvider),
    profiles: ref.watch(profileRepositoryProvider),
  ),
);

final knownDeviceTokensProvider = Provider<KnownDeviceTokens>(
  (ref) => const SecureKnownDeviceTokens(FlutterSecureStorage()),
);

final signInWithPasswordProvider = Provider<SignInWithPassword>(
  (ref) => SignInWithPassword(
    auth: ref.watch(authRepositoryProvider),
    knownDeviceTokens: ref.watch(knownDeviceTokensProvider),
    keepSignedInAccount: ref.watch(keepSignedInAccountProvider),
  ),
);

final signOutOfThisDeviceProvider = Provider<SignOutOfThisDevice>(
  (ref) => SignOutOfThisDevice(
    sessions: ref.watch(sessionsRepositoryProvider),
    google: ref.watch(googleIdentityGatewayProvider),
    session: ref.watch(localSessionProvider),
  ),
);

final requestAccountDeletionProvider = Provider<RequestAccountDeletion>(
  (ref) => RequestAccountDeletion(
    profiles: ref.watch(profileRepositoryProvider),
    sessions: ref.watch(sessionsRepositoryProvider),
    auth: ref.watch(authRepositoryProvider),
    google: ref.watch(googleIdentityGatewayProvider),
    session: ref.watch(localSessionProvider),
  ),
);
