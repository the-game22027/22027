import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/presentation/view_models/account_deletion_notice.dart';

/// Signing in with a username and password (`PasswordSignIn.dc.html`, ADR-0031). The router
/// leaves the screen once the session is kept.
class PasswordSignInViewModel extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      ref.read(accountDeletionNoticeProvider.notifier).dismissNotice();
      await ref
          .read(signInWithPasswordProvider)
          .signIn(username: username.trim(), password: password);
    });
    if (ref.mounted) state = result;
  }
}

final passwordSignInViewModelProvider =
    NotifierProvider.autoDispose<PasswordSignInViewModel, AsyncValue<void>>(
      PasswordSignInViewModel.new,
    );
