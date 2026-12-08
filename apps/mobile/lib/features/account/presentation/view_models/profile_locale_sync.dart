import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';

/// TODO(DEC-63): recommended default. When a signed-in player changes the app language, the
/// profile `locale` follows, so the server answers in the same language on every device.
/// Best effort: offline, the local choice still applies.
///
/// Watched by the root widget so the listener lives as long as the app.
final profileLocaleSyncProvider = Provider<void>((ref) {
  ref.listen(appLanguageControllerProvider, (previous, next) async {
    if (previous == null || previous == next) return;
    if (!ref.read(localSessionProvider).isSignedIn) return;
    try {
      await ref
          .read(profileRepositoryProvider)
          .updatePlayerAccountProfile(ProfileChanges(locale: next.code));
      if (ref.mounted) ref.invalidate(profileViewModelProvider);
    } on AppError {
      // The next language change sends it again.
    }
  });
});
