import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/account/account_routes.dart';
import 'package:the_game/features/account/presentation/view_models/password_form_errors.dart';
import 'package:the_game/features/account/presentation/view_models/password_register_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_extras.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_fields.dart';
import 'package:the_game/features/account/presentation/widgets/password_form_layout.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_banners.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Creating an account with a username and password
/// (`design/preview/project/PasswordRegister.dc.html`). The rules are hints here; the server
/// checks them (DEC-49, DEC-92) and its answer shows under the field it is about.
class PasswordRegisterScreen extends ConsumerStatefulWidget {
  const PasswordRegisterScreen({super.key});

  @override
  ConsumerState<PasswordRegisterScreen> createState() =>
      _PasswordRegisterScreenState();
}

class _PasswordRegisterScreenState
    extends ConsumerState<PasswordRegisterScreen> {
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

  void _register() {
    if (!_canSubmit) return;
    ref
        .read(passwordRegisterViewModelProvider.notifier)
        .register(username: _username.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final register = ref.watch(passwordRegisterViewModelProvider);
    final errors = switch (register) {
      AsyncError(:final error) => assignPasswordFormError(
        error,
        l10n,
        isRegistering: true,
      ),
      _ => const PasswordFormErrors(),
    };
    return PasswordFormLayout(
      title: l10n.passwordRegisterTitle,
      fields: [
        if (errors.banner != null) SignInErrorBanner(message: errors.banner!),
        PasswordFormField(
          fieldKey: const Key('password-register-username'),
          label: l10n.signInUsernameLabel,
          labelHint: l10n.passwordRegisterUsernameHint,
          controller: _username,
          isPassword: false,
          note: l10n.signInUsernameRuleHint,
          error: errors.username,
          autofillHints: const [AutofillHints.newUsername],
        ),
        PasswordFormField(
          fieldKey: const Key('password-register-password'),
          label: l10n.passwordLabel,
          controller: _password,
          isPassword: true,
          note: l10n.passwordRegisterPasswordHint,
          error: errors.password,
          autofillHints: const [AutofillHints.newPassword],
          onSubmitted: (_) => _register(),
        ),
        NoPasswordRecoveryWarning(message: l10n.passwordRegisterNoRecovery),
      ],
      actions: [
        AccentButton(
          key: const Key('password-register-submit'),
          label: l10n.passwordRegisterSubmit,
          isBusy: register.isLoading,
          onPressed: _canSubmit ? _register : null,
        ),
        const SizedBox(height: MatchSpacing.small),
        PasswordFormSwitchLink(
          prompt: l10n.passwordRegisterHaveAccountPrompt,
          linkLabel: l10n.passwordRegisterSignInLink,
          onPressed: () => context.pushReplacement(passwordSignInRoute),
        ),
      ],
    );
  }
}
