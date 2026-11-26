import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/presentation/view_models/account_deletion_notice.dart';

/// State of the dev sign-in form: idle/data, loading while the request runs, error to show.
class DevSignInViewModel extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> signIn({required String subject, String? displayName}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final account = await ref
          .read(authRepositoryProvider)
          .signInWithDevAccount(subject: subject, displayName: displayName);
      ref.read(accountDeletionNoticeProvider.notifier).dismissNotice();
      await ref.read(keepSignedInAccountProvider)(account);
    });
    // On success the router has already left the screen, which disposes this view model.
    if (ref.mounted) state = result;
  }
}

final devSignInViewModelProvider =
    NotifierProvider.autoDispose<DevSignInViewModel, AsyncValue<void>>(
      DevSignInViewModel.new,
    );
