import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/domain/models/account_deletion_outcome.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/account_view_model.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/account_actions_card.dart';
import 'package:the_game/features/account/presentation/widgets/account_dialogs.dart';
import 'package:the_game/features/account/presentation/widgets/account_offline_check.dart';
import 'package:the_game/features/account/presentation/widgets/account_player_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Signed-in player's account screen (`Account.dc.html`): player card, settings shortcut,
/// signed-in devices, linked accounts, sign-out, and account deletion.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  Future<void> _confirmAndDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await askToConfirmAccountDeletion(context);
    if (isConfirmed != true || !context.mounted) return;

    final config = ref.read(appConfigProvider);
    void showMessage(String message) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }

    try {
      final outcome = await ref
          .read(accountViewModelProvider.notifier)
          .deleteAccount(
            askHowToReauthenticate: () => context.mounted
                ? askHowToReauthenticate(context, config)
                : Future.value(),
          );
      switch (outcome) {
        case AccountDeletionRequested():
          return; // Signed out: the router shows the sign-in screen and its notice.
        case ReauthenticatedAsDifferentAccount():
          showMessage(l10n.reauthenticatedAsDifferentAccount);
        case ReauthenticationRequired():
          showMessage(l10n.errorRecentSignInRequired);
        case ReauthenticationCancelled():
          break;
      }
    } on GoogleSignInUnavailableError {
      showMessage(l10n.googleSignInUnavailable);
    } on Object catch (error) {
      showMessage(describeErrorForUser(error, l10n));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isBusy = ref.watch(accountViewModelProvider);
    final profileState = ref.watch(profileViewModelProvider);
    final profileError = profileState.error;
    final showOfflineBanner =
        profileError != null && isAccountOfflineError(profileError);
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (showOfflineBanner)
              OfflineBanner(message: l10n.accountOfflineBanner),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  MatchSpacing.screenGutter,
                  MatchSpacing.large,
                  MatchSpacing.screenGutter,
                  MatchSpacing.huge,
                ),
                children: [
                  Row(
                    children: [
                      if (canPop) ...[
                        Material(
                          color: NightMatchColors.raised,
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            constraints: const BoxConstraints.tightFor(
                              width: MatchSizes.touchTarget,
                              height: MatchSizes.touchTarget,
                            ),
                            icon: Icon(
                              isRtl ? Icons.chevron_right : Icons.chevron_left,
                              color: NightMatchColors.ink,
                            ),
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        const SizedBox(width: MatchSpacing.medium),
                      ],
                      Expanded(
                        child: Text(
                          l10n.accountTabTitle,
                          style: context.matchText.headlineLarge,
                        ),
                      ),
                      Material(
                        color: NightMatchColors.raised,
                        shape: const CircleBorder(),
                        child: IconButton(
                          key: const Key('open-settings'),
                          tooltip: l10n.accountSettingsTooltip,
                          constraints: const BoxConstraints.tightFor(
                            width: MatchSizes.touchTarget,
                            height: MatchSizes.touchTarget,
                          ),
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: NightMatchColors.ink,
                          ),
                          onPressed: () => context.push(AppRoutes.settings),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MatchSpacing.large),
                  switch (profileState) {
                    AsyncData(:final value) => AccountPlayerCard(
                      profile: value,
                      onEditPressed: () =>
                          context.push(AppRoutes.accountProfile),
                    ),
                    AsyncError(:final error) => ErrorCard(
                      title: l10n.accountTabTitle,
                      message: describeErrorForUser(error, l10n),
                      retryLabel: l10n.tryAgainButton,
                      onRetry: () => ref.invalidate(profileViewModelProvider),
                    ),
                    _ => const LoadingCards(count: 1),
                  },
                  const SizedBox(height: MatchSpacing.extraLarge),
                  AccountActionsCard(
                    isBusy: isBusy,
                    linkedIdentities:
                        profileState.asData?.value.linkedIdentities ?? const [],
                    onOpenSessions: () =>
                        context.push(AppRoutes.accountSessions),
                    onSignOut: () =>
                        ref.read(accountViewModelProvider.notifier).signOut(),
                    onDeleteAccount: () =>
                        _confirmAndDeleteAccount(context, ref),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
