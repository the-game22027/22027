import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/account/account_providers.dart';

/// Creating an account with a username and password (`PasswordRegister.dc.html`, ADR-0031).
/// The router then opens the player card, where the name and team can be set.
class PasswordRegisterViewModel extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> register({
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref
          .read(signInWithPasswordProvider)
          .register(username: username.trim(), password: password),
    );
    if (ref.mounted) state = result;
  }
}

final passwordRegisterViewModelProvider =
    NotifierProvider.autoDispose<PasswordRegisterViewModel, AsyncValue<void>>(
      PasswordRegisterViewModel.new,
    );
