import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/account_deletion_notice.dart';

/// Signing in with Google: closing the picker is not an error; a device without Google is
/// [GoogleSignInUnavailableError].
class GoogleSignInViewModel extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final identity = await ref
          .read(googleIdentityGatewayProvider)
          .requestGoogleIdToken();
      switch (identity) {
        case GoogleSignInCancelled():
          return;
        case GoogleSignInUnavailable(:final reason):
          throw GoogleSignInUnavailableError(reason);
        case GoogleIdTokenReceived(:final idToken):
          final account = await ref
              .read(authRepositoryProvider)
              .signInWithGoogle(idToken: idToken);
          ref.read(accountDeletionNoticeProvider.notifier).dismissNotice();
          await ref.read(keepSignedInAccountProvider)(account);
      }
    });
    if (ref.mounted) state = result;
  }
}

final googleSignInViewModelProvider =
    NotifierProvider.autoDispose<GoogleSignInViewModel, AsyncValue<void>>(
      GoogleSignInViewModel.new,
    );
