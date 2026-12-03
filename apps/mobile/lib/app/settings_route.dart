import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/presentation/actions/confirm_and_delete_account.dart';
import 'package:the_game/features/account/presentation/view_models/account_view_model.dart';
import 'package:the_game/features/account/presentation/view_models/sessions_view_model.dart';
import 'package:the_game/features/settings/presentation/views/settings_screen.dart';

/// Settings, open to a signed-out player too (screens-plan §3.3). It lives in the app layer because
/// it reads the session and the account feature, which `features/settings` never imports: a
/// signed-in player gets the account group with real actions, a signed-out one the language alone.
final List<RouteBase> settingsRoutes = [
  GoRoute(
    path: AppRoutes.settings,
    builder: (context, state) => const _SettingsWithAccount(),
  ),
];

class _SettingsWithAccount extends ConsumerWidget {
  const _SettingsWithAccount();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSignedIn = ref.watch(sessionControllerProvider).value != null;
    if (!isSignedIn) return const SettingsScreen();
    final deviceCount = ref.watch(sessionsViewModelProvider).value?.length;
    return SettingsScreen(
      devicesDetail: deviceCount?.toString(),
      onSignOut: () => ref.read(accountViewModelProvider.notifier).signOut(),
      onDeleteAccount: () => confirmAndDeleteAccount(context, ref),
    );
  }
}
