import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/signed_in_account.dart';
import 'package:the_game/features/account/domain/ports/known_device_tokens.dart';
import 'package:the_game/features/account/domain/repositories/auth_repository.dart';
import 'package:the_game/features/account/presentation/views/password_register_screen.dart';
import 'package:the_game/features/account/presentation/views/password_sign_in_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../helpers/test_overrides.dart';

/// `PasswordSignIn.dc.html` and `PasswordRegister.dc.html`: the server's refusals land where
/// the artboards draw them, and the known-device token for the name is sent back.
void main() {
  late _RefusingAuth auth;
  late _InMemoryTokens tokens;

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required String refusalCode,
    int status = 401,
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    auth = _RefusingAuth(ApiProblem(status: status, code: refusalCode));
    tokens = _InMemoryTokens();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await createTestOverrides(),
          authRepositoryProvider.overrideWithValue(auth),
          knownDeviceTokensProvider.overrideWithValue(tokens),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillAndSubmit(WidgetTester tester, String prefix) async {
    await tester.enterText(find.byKey(Key('$prefix-username')), 'm_adel');
    await tester.enterText(
      find.byKey(Key('$prefix-password')),
      'correct horse',
    );
    await tester.pump(); // the button turns on once both fields have text
    await tester.tap(find.byKey(Key('$prefix-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('a wrong password shows the red card and sends the kept token', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const PasswordSignInScreen(),
      refusalCode: 'INVALID_CREDENTIALS',
    );
    tokens.saved['m_adel'] = 'device-1';

    await fillAndSubmit(tester, 'password-sign-in');

    expect(find.text('Wrong username or password.'), findsOneWidget);
    expect(auth.sentKnownDeviceToken, 'device-1');
  });

  testWidgets('a taken username shows under the username field', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const PasswordRegisterScreen(),
      refusalCode: 'USERNAME_TAKEN',
      status: 409,
    );

    await fillAndSubmit(tester, 'password-register');

    expect(find.text('That username is taken. Try another.'), findsOneWidget);
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets(
      'matches PasswordSignIn, wrong state, in ${locale.languageCode}',
      (tester) async {
        await pumpScreen(
          tester,
          const PasswordSignInScreen(),
          refusalCode: 'INVALID_CREDENTIALS',
          locale: locale,
        );
        await fillAndSubmit(tester, 'password-sign-in');
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/password_sign_in_${locale.languageCode}.png',
          ),
        );
      },
    );

    testWidgets(
      'matches PasswordRegister, taken state, in ${locale.languageCode}',
      (tester) async {
        await pumpScreen(
          tester,
          const PasswordRegisterScreen(),
          refusalCode: 'USERNAME_TAKEN',
          status: 409,
          locale: locale,
        );
        await fillAndSubmit(tester, 'password-register');
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/password_register_${locale.languageCode}.png',
          ),
        );
      },
    );
  }
}

class _InMemoryTokens implements KnownDeviceTokens {
  final saved = <String, String>{};

  @override
  Future<String?> readTokenForUsername(String username) async =>
      saved[username];

  @override
  Future<void> rememberTokenForUsername(String username, String token) async =>
      saved[username] = token;
}

class _RefusingAuth implements AuthRepository {
  _RefusingAuth(this.problem);

  final ApiProblem problem;
  String? sentKnownDeviceToken;

  @override
  Future<SignedInAccount> signInWithUsernameAndPassword({
    required String username,
    required String password,
    String? knownDeviceToken,
  }) async {
    sentKnownDeviceToken = knownDeviceToken;
    throw ApiProblemError(problem);
  }

  @override
  Future<SignedInAccount> registerWithUsernameAndPassword({
    required String username,
    required String password,
  }) async => throw ApiProblemError(problem);

  @override
  Future<SignedInAccount> signInWithDevAccount({
    required String subject,
    String? displayName,
  }) => throw UnimplementedError();

  @override
  Future<SignedInAccount> signInWithGoogle({required String idToken}) =>
      throw UnimplementedError();
}
