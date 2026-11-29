import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Where a failed password sign-in or sign-up shows its message: the red card above the form,
/// or under the username or the password field.
class PasswordFormErrors {
  const PasswordFormErrors({this.banner, this.username, this.password});

  final String? banner;
  final String? username;
  final String? password;
}

/// Maps the server's codes (`04-auth.md` §3.6) to messages. The format and length rules stay on
/// the server (DEC-49, DEC-92), so the app only shows what it answered.
PasswordFormErrors assignPasswordFormError(
  Object error,
  AppLocalizations l10n, {
  required bool isRegistering,
}) {
  if (error is ApiProblemError) {
    final problem = error.problem;
    switch (problem.code) {
      case 'INVALID_CREDENTIALS':
        return PasswordFormErrors(banner: l10n.passwordSignInWrongCredentials);
      case 'TOO_MANY_ATTEMPTS':
        return PasswordFormErrors(banner: l10n.passwordSignInTooManyAttempts);
      case 'TRY_AGAIN_LATER':
        return PasswordFormErrors(
          banner: isRegistering
              ? l10n.passwordRegisterBusy
              : l10n.passwordSignInBusy,
        );
      case 'USERNAME_TAKEN':
        return PasswordFormErrors(username: l10n.passwordRegisterUsernameTaken);
      case 'USERNAME_RESERVED':
        return PasswordFormErrors(
          username: l10n.passwordRegisterUsernameReserved,
        );
      case 'USERNAME_INVALID':
        return PasswordFormErrors(username: l10n.signInUsernameFormatError);
      case 'PASSWORD_INVALID':
        return PasswordFormErrors(
          password: l10n.passwordRegisterPasswordInvalid,
        );
      case 'VALIDATION_FAILED':
        final fields = problem.errors.map((fieldError) => fieldError.field);
        return PasswordFormErrors(
          username: fields.contains('username') ? l10n.fieldValueInvalid : null,
          password: fields.contains('password') ? l10n.fieldValueInvalid : null,
        );
    }
  }
  return PasswordFormErrors(banner: describeErrorForUser(error, l10n));
}
