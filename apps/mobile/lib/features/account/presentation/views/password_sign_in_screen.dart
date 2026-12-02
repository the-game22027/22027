import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/account/account_routes.dart';
import 'package:the_game/features/account/presentation/view_models/password_form_errors.dart';
import 'package:the_game/features/account/presentation/view_models/password_sign_in_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_extras.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_fields.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_layout.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_banners.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Signing in with a username and password (`design/preview/project/PasswordSignIn.dc.html`).
class PasswordSignInScreen extends ConsumerStatefulWidget {
  const PasswordSignInScreen({super.key});

  @override
  ConsumerState<PasswordSignInScreen> createState() =>
      _PasswordSignInScreenState();
}

class _PasswordSignInScreenState extends ConsumerState<PasswordSignInScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final controller in [_username, _password]) {
      controller.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _username.text.trim().isNotEmpty && _password.text.isNotEmpty;

  void _signIn() {
    if (!_canSubmit) return;
    ref
        .read(passwordSignInViewModelProvider.notifier)
        .signIn(username: _username.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signIn = ref.watch(passwordSignInViewModelProvider);
    final errors = switch (signIn) {
      AsyncError(:final error) => assignPasswordFormError(
        error,
        l10n,
        isRegistering: false,
      ),
      _ => const PasswordFormErrors(),
    };
    return PasswordFormLayout(
      title: l10n.passwordSignInTitle,
      fields: [
        if (errors.banner != null) SignInErrorBanner(message: errors.banner!),
        PasswordFormField(
          fieldKey: const Key('password-sign-in-username'),
          label: l10n.signInUsernameLabel,
          controller: _username,
          isPassword: false,
          error: errors.username,
          autofillHints: const [AutofillHints.username],
        ),
        PasswordFormField(
          fieldKey: const Key('password-sign-in-password'),
          label: l10n.passwordLabel,
          controller: _password,
          isPassword: true,
          error: errors.password,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _signIn(),
        ),
        Text(
          l10n.passwordSignInForgotNote,
          style: context.matchText.caption.copyWith(fontSize: 13, height: 1.6),
        ),
      ],
      actions: [
        AccentButton(
          key: const Key('password-sign-in-submit'),
          label: l10n.passwordSignInSubmit,
          isBusy: signIn.isLoading,
          onPressed: _canSubmit ? _signIn : null,
        ),
        const SizedBox(height: MatchSpacing.small),
        PasswordFormSwitchLink(
          prompt: l10n.passwordSignInNoAccountPrompt,
          linkLabel: l10n.passwordSignInCreateAccountLink,
          onPressed: () => context.pushReplacement(passwordRegisterRoute),
        ),
      ],
    );
  }
}
