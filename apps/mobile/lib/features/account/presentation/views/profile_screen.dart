import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/errors/app_error.dart';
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
    final profileError = profile.error;
    final showOfflineBanner =
        profileError != null && isOfflineError(profileError);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: PitchWorld(
        presence: WorldPresence.faint,
        child: KeyboardInsetPadding(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showOfflineBanner)
                SafeArea(
                  bottom: false,
                  child: OfflineBanner(message: l10n.accountOfflineBanner),
                ),
              ScreenHeader(title: l10n.profileTitle),
              Expanded(
                child: switch (profile) {
                  AsyncData(:final value) => ProfileForm(profile: value),
                  AsyncError(:final error) => Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(
                        MatchSpacing.extraLarge,
                      ),
                      child: ErrorCard(
                        title: l10n.profileTitle,
                        message: describeErrorForUser(error, l10n),
                        retryLabel: l10n.tryAgainButton,
                        onRetry: () => ref.invalidate(profileViewModelProvider),
                      ),
                    ),
                  ),
                  _ => const Padding(
                    padding: EdgeInsetsDirectional.all(
                      MatchSpacing.screenGutter,
                    ),
                    child: LoadingCards(),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
