import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/widgets/app_bar_shortcuts.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/account_deletion_notice.dart';
import 'package:the_game/features/account/presentation/view_models/google_sign_in_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_banners.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_provider_buttons.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Sign-in screen on the Night match pitch (`design/preview/project/SignIn.dc.html`, DEC-26).
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(appConfigProvider);
    final googleSignIn = ref.watch(googleSignInViewModelProvider);
    final isDeletionNoticeVisible = ref.watch(accountDeletionNoticeProvider);

    return Scaffold(
      body: PitchWorld(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      MatchSpacing.extraLarge,
                      MatchSpacing.small,
                      MatchSpacing.extraLarge,
                      MatchSpacing.bottomSafeGap,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              l10n.signInTitle,
                              style: context.matchText.caption,
                            ),
                            const Spacer(),
                            ...buildAppBarShortcuts(context),
                          ],
                        ),
                        if (isDeletionNoticeVisible) ...[
                          const SizedBox(height: MatchSpacing.small),
                          AccountDeletionNoticeBanner(
                            message: l10n.accountDeletionRequestedNotice,
                            dismissLabel: l10n.dismissButton,
                            onDismiss: () => ref
                                .read(accountDeletionNoticeProvider.notifier)
                                .dismissNotice(),
                          ),
                        ],
                        const Spacer(flex: 2),
                        Text(
                          l10n.appTitle,
                          textAlign: TextAlign.center,
                          style: context.matchText.headlineLarge.copyWith(
                            fontSize: 72,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: MatchSpacing.small),
                        Text(
                          l10n.signInTagline,
                          textAlign: TextAlign.center,
                          style: context.matchText.body.copyWith(
                            fontSize: 17,
                            color: NightMatchColors.muted,
                          ),
                        ),
                        const Spacer(flex: 2),
                        Text(
                          l10n.signInFirstTimeHint,
                          textAlign: TextAlign.center,
                          style: context.matchText.caption.copyWith(
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: MatchSpacing.medium),
                        if (googleSignIn case AsyncError(:final error)) ...[
                          SignInErrorBanner(
                            message: error is GoogleSignInUnavailableError
                                ? l10n.googleSignInUnavailable
                                : describeErrorForUser(error, l10n),
                          ),
                          const SizedBox(height: MatchSpacing.medium),
                        ],
                        OAuthProviderButton(
                          key: const Key('continue-with-google'),
                          badgeText: 'G',
                          label: l10n.signInContinueWithGoogle,
                          isPrimary: true,
                          isBusy: googleSignIn.isLoading,
                          onPressed: !config.isGoogleSignInConfigured
                              ? null
                              : () => ref
                                    .read(
                                      googleSignInViewModelProvider.notifier,
                                    )
                                    .signInWithGoogle(),
                        ),
                        const SizedBox(height: MatchSpacing.small),
                        // Facebook and X auth endpoints are pending in the backend (DEC-26).
                        OAuthProviderButton(
                          key: const Key('continue-with-facebook'),
                          badgeText: 'f',
                          label: l10n.signInContinueWithFacebook,
                          onPressed: null,
                        ),
                        const SizedBox(height: MatchSpacing.small),
                        OAuthProviderButton(
                          key: const Key('continue-with-x'),
                          badgeText: 'X',
                          label: l10n.signInContinueWithX,
                          onPressed: null,
                        ),
                        if (!config.isGoogleSignInConfigured) ...[
                          const SizedBox(height: MatchSpacing.small),
                          Text(
                            l10n.googleSignInNotConfigured,
                            textAlign: TextAlign.center,
                            style: context.matchText.caption,
                          ),
                        ],
                        const SizedBox(height: MatchSpacing.medium),
                        Text.rich(
                          TextSpan(
                            text: l10n.signInLegalPrefix,
                            children: [
                              TextSpan(
                                text: l10n.signInLegalTerms,
                                style: const TextStyle(
                                  color: NightMatchColors.ink,
                                ),
                              ),
                              TextSpan(text: l10n.signInLegalAnd),
                              TextSpan(
                                text: l10n.signInLegalPrivacy,
                                style: const TextStyle(
                                  color: NightMatchColors.ink,
                                ),
                              ),
                              const TextSpan(text: '.'),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: context.matchText.caption,
                        ),
                        if (config.isDevFlavor) ...[
                          const SizedBox(height: MatchSpacing.small),
                          Center(
                            child: TextButton(
                              onPressed: () =>
                                  context.push(AppRoutes.devSignIn),
                              child: Text(l10n.openDevSignInButton),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
