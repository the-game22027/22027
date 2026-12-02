import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/widgets/app_language_button.dart';
import 'package:the_game/features/account/account_routes.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/account_deletion_notice.dart';
import 'package:the_game/features/account/presentation/view_models/google_sign_in_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_banners.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_buttons.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_hero.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_legal_text.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_mode_tabs.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_panel.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Sign-in screen on the Night match pitch (`design/preview/project/SignIn.dc.html`, DEC-26).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  SignInMode _mode = SignInMode.signIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(appConfigProvider);
    final googleSignIn = ref.watch(googleSignInViewModelProvider);
    final isDeletionNoticeVisible = ref.watch(accountDeletionNoticeProvider);

    return Scaffold(
      body: PitchWorld(
        presence: WorldPresence.faint,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          MatchSpacing.screenGutter,
                          MatchSpacing.small,
                          MatchSpacing.screenGutter,
                          0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [AppLanguageButton()],
                        ),
                      ),
                    ),
                    if (isDeletionNoticeVisible)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          MatchSpacing.screenGutter,
                          MatchSpacing.small,
                          MatchSpacing.screenGutter,
                          0,
                        ),
                        child: AccountDeletionNoticeBanner(
                          message: l10n.accountDeletionRequestedNotice,
                          dismissLabel: l10n.dismissButton,
                          onDismiss: () => ref
                              .read(accountDeletionNoticeProvider.notifier)
                              .dismissNotice(),
                        ),
                      ),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(MatchSpacing.large),
                        child: Center(child: SignInHero()),
                      ),
                    ),
                    SignInPanel(
                      children: [
                        SignInModeTabs(
                          selected: _mode,
                          onSelected: (mode) => setState(() => _mode = mode),
                        ),
                        const SizedBox(height: MatchSpacing.large),
                        if (googleSignIn case AsyncError(:final error)) ...[
                          SignInErrorBanner(
                            message: error is GoogleSignInUnavailableError
                                ? l10n.googleSignInUnavailable
                                : describeErrorForUser(error, l10n),
                          ),
                          const SizedBox(height: MatchSpacing.medium),
                        ],
                        SignInButtons(
                          mode: _mode,
                          isGoogleBusy: googleSignIn.isLoading,
                          onGoogle: !config.isGoogleSignInConfigured
                              ? null
                              : () => ref
                                    .read(
                                      googleSignInViewModelProvider.notifier,
                                    )
                                    .signInWithGoogle(),
                          onUsernameAndPassword: () => context.push(
                            _mode == SignInMode.register
                                ? passwordRegisterRoute
                                : passwordSignInRoute,
                          ),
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
                        SignInLegalText(mode: _mode),
                        if (config.isDevFlavor)
                          Center(
                            child: TextButton(
                              onPressed: () =>
                                  context.push(AppRoutes.devSignIn),
                              child: Text(l10n.openDevSignInButton),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
