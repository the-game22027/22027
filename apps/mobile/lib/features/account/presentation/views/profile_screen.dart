import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/profile_form.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Display name and username. The language lives in Settings and is synced to the profile
/// (DEC-63), so it is not edited twice.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: switch (profile) {
        AsyncData(:final value) => ProfileForm(profile: value),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeErrorForUser(error, l10n)),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => ref.invalidate(profileViewModelProvider),
                  child: Text(l10n.tryAgainButton),
                ),
              ],
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
