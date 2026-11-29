import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/presentation/view_models/profile_form_errors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

void main() {
  final english = lookupAppLocalizations(const Locale('en'));

  group('assignProfileSaveErrorToFields', () {
    ProfileFormErrors assign(
      String code, {
      List<ApiFieldError> errors = const [],
    }) => assignProfileSaveErrorToFields(
      ApiProblemError(ApiProblem(status: 400, code: code, errors: errors)),
      english,
    );

    test('puts username and display-name codes on their fields', () {
      expect(assign('USERNAME_TAKEN').username, english.usernameTaken);
      expect(assign('USERNAME_INVALID').username, english.usernameInvalid);
      expect(assign('USERNAME_RESERVED').username, english.usernameInvalid);
      expect(
        assign('USERNAME_CHANGE_TOO_SOON').username,
        english.usernameChangeTooSoon,
      );
      expect(
        assign('DISPLAY_NAME_INVALID').displayName,
        english.displayNameInvalid,
      );
    });

    test('puts VALIDATION_FAILED field errors on the matching field', () {
      final errors = assign(
        'VALIDATION_FAILED',
        errors: const [ApiFieldError(field: 'username', code: 'maxLength')],
      );

      expect(errors.username, english.fieldValueInvalid);
      expect(errors.displayName, isNull);
      expect(errors.form, isNull);
    });

    test('shows anything else above the form', () {
      final errors = assignProfileSaveErrorToFields(
        const ServerUnreachableError(),
        english,
      );

      expect(errors.form, english.errorServerUnreachable);
    });
  });
}
