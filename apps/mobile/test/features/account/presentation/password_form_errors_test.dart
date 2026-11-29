import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/presentation/view_models/password_form_errors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

void main() {
  final english = lookupAppLocalizations(const Locale('en'));

  PasswordFormErrors assign(String code, {bool isRegistering = false}) =>
      assignPasswordFormError(
        ApiProblemError(ApiProblem(status: 400, code: code)),
        english,
        isRegistering: isRegistering,
      );

  test('sign-in refusals go to the red card above the form', () {
    expect(
      assign('INVALID_CREDENTIALS').banner,
      english.passwordSignInWrongCredentials,
    );
    expect(
      assign('TOO_MANY_ATTEMPTS').banner,
      english.passwordSignInTooManyAttempts,
    );
    expect(assign('TRY_AGAIN_LATER').banner, english.passwordSignInBusy);
    expect(
      assign('TRY_AGAIN_LATER', isRegistering: true).banner,
      english.passwordRegisterBusy,
    );
  });

  test('username and password codes go under their field', () {
    expect(
      assign('USERNAME_TAKEN').username,
      english.passwordRegisterUsernameTaken,
    );
    expect(
      assign('USERNAME_RESERVED').username,
      english.passwordRegisterUsernameReserved,
    );
    expect(
      assign('USERNAME_INVALID').username,
      english.signInUsernameFormatError,
    );
    expect(
      assign('PASSWORD_INVALID').password,
      english.passwordRegisterPasswordInvalid,
    );
    expect(assign('USERNAME_TAKEN').banner, isNull);
  });

  test('anything else is described on the red card', () {
    final errors = assign('SOMETHING_NEW');
    expect(errors.banner, isNotNull);
    expect(errors.username, isNull);
  });
}
