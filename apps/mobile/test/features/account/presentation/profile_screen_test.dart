import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/features/account/presentation/views/profile_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/in_memory_token_storage.dart';
import '../../../helpers/test_overrides.dart';

void main() {
  testWidgets('a taken username shows its message under the username field', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter(
      (request) => request.method == 'PATCH'
          ? problemResponse(409, 'USERNAME_TAKEN')
          : jsonResponse(meJson),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: await createTestOverrides(
          tokenStorage: InMemoryTokenStorage(testSession),
          httpClientAdapter: adapter,
        ),
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('profile-username')), 'bob');
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();

    expect(find.text('This username is already taken.'), findsOneWidget);
  });
}
