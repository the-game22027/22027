import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/settings/domain/models/app_language_option.dart';
import 'package:the_game/features/settings/presentation/view_models/settings_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedLanguage = ref.watch(
      settingsViewModelProvider.select((state) => state.selectedLanguage),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
            child: Text(
              l10n.languageSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          RadioGroup<AppLanguageOption>(
            groupValue: selectedLanguage,
            onChanged: (language) {
              if (language == null) return;
              // The language changes at once; saving it to disk can finish in the background.
              unawaited(
                ref
                    .read(settingsViewModelProvider.notifier)
                    .selectLanguage(language),
              );
            },
            child: Column(
              children: [
                for (final language in AppLanguageOption.values)
                  RadioListTile<AppLanguageOption>(
                    key: Key('language-${language.code}'),
                    value: language,
                    // Each language is written in itself, so a player can always find their own.
                    title: Text(switch (language) {
                      AppLanguageOption.arabic => l10n.languageNameArabic,
                      AppLanguageOption.english => l10n.languageNameEnglish,
                    }),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
