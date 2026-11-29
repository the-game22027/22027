import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shown once on the sign-in screen after a deletion request.
class AccountDeletionNoticeController extends Notifier<bool> {
  @override
  bool build() => false;

  void showNotice() => state = true;

  void dismissNotice() => state = false;
}

final accountDeletionNoticeProvider =
    NotifierProvider<AccountDeletionNoticeController, bool>(
      AccountDeletionNoticeController.new,
    );
