import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/glass_circle_button.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The language switch of the signed-out screens: shows the current language's letter, and a
/// tap switches between Arabic and English.
class AppLanguageButton extends ConsumerWidget {
  const AppLanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(appLanguageControllerProvider);
    return GlassCircleButton(
      key: const Key('app-language-button'),
      letter: l10n.languageButtonLetter,
      semanticsLabel: l10n.languageButtonLabel,
      onPressed: () => unawaited(
        ref
            .read(appLanguageControllerProvider.notifier)
            .changeLanguage(
              language == AppLanguage.arabic
                  ? AppLanguage.english
                  : AppLanguage.arabic,
            ),
      ),
    );
  }
}
