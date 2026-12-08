import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/account/presentation/view_models/password_form_errors.dart';
import 'package:the_game/features/account/presentation/view_models/password_sign_in_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_fields.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_layout.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_banners.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_mode_tabs.dart';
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
      mode: SignInMode.signIn,
      title: l10n.passwordSignInTitle,
      subtitle: l10n.passwordSignInSubtitle,
      logoSize: 84,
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
      ],
      submitButton: AccentButton(
        key: const Key('password-sign-in-submit'),
        label: l10n.passwordSignInSubmit,
        isBusy: signIn.isLoading,
        onPressed: _canSubmit ? _signIn : null,
      ),
      footnote: Text(
        l10n.passwordSignInForgotNote,
        textAlign: TextAlign.center,
        style: context.matchText.caption.copyWith(height: 1.6),
      ),
    );
  }
}
