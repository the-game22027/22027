import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/app/language_data_sync.dart';
import 'package:the_game/app/router.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/core/storage/clear_player_photos_on_sign_out.dart';
import 'package:the_game/features/account/presentation/view_models/profile_locale_sync.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/foreground_battle_socket.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class TheGameApp extends ConsumerWidget {
  const TheGameApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(profileLocaleSyncProvider)
      ..watch(languageDataSyncProvider)
      ..watch(foregroundBattleSocketProvider)
      ..watch(clearPlayerPhotosOnSignOutProvider);
    final language = ref.watch(appLanguageControllerProvider);
    return MaterialApp.router(
      // No red "DEBUG" ribbon in debug builds (PO, 2026-12-06).
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Setting the locale also sets the text direction: Arabic → right-to-left.
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildNightMatchTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
