import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import 'package:the_game/features/account/presentation/views/account_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this.profile);

  final PlayerAccountProfile profile;

  @override
  Future<PlayerAccountProfile> fetchPlayerAccountProfile() async => profile;

  @override
  Future<PlayerAccountProfile> updatePlayerAccountProfile(
    ProfileChanges changes,
  ) async => profile;

  @override
  Future<PlayerAccountProfile> uploadAvatar(
    Uint8List bytes,
    String filename,
  ) async => profile;

  @override
  Future<PlayerAccountProfile> deleteAvatar() async => profile;

  @override
  Future<void> requestAccountDeletion() async {}
}

void main() {
  const arabicProfile = PlayerAccountProfile(
    userId: 'u-1',
    displayName: 'محمد عادل',
    username: 'm_adel',
    locale: 'ar',
    linkedIdentities: [
      LinkedIdentity(
        id: 'id-1',
        provider: SignInProvider.google,
        label: 'm_adel@example.com',
      ),
    ],
  );

  const englishProfile = PlayerAccountProfile(
    userId: 'u-2',
    displayName: 'Mohamed Adel',
    username: 'm_adel',
    locale: 'en',
    linkedIdentities: [
      LinkedIdentity(
        id: 'id-2',
        provider: SignInProvider.google,
        label: 'm_adel@example.com',
      ),
    ],
  );

  Future<void> pumpAccount(
    WidgetTester tester, {
    required Locale locale,
    required PlayerAccountProfile profile,
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            _FakeProfileRepository(profile),
          ),
        ],
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AccountScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders Arabic player card and account actions', (tester) async {
    await pumpAccount(
      tester,
      locale: const Locale('ar'),
      profile: arabicProfile,
    );

    expect(find.text('محمد عادل'), findsOneWidget);
    expect(find.text('@m_adel'), findsOneWidget);
    expect(find.byKey(const Key('open-profile')), findsOneWidget);
    expect(find.byKey(const Key('open-settings')), findsOneWidget);
    expect(find.byKey(const Key('open-sessions')), findsOneWidget);
    expect(find.byKey(const Key('sign-out')), findsOneWidget);
    expect(find.byKey(const Key('delete-account')), findsOneWidget);

    await expectLater(
      find.byType(AccountScreen),
      matchesGoldenFile('goldens/account_ar.png'),
    );
  });

  testWidgets('renders English player card and account actions', (
    tester,
  ) async {
    await pumpAccount(
      tester,
      locale: const Locale('en'),
      profile: englishProfile,
    );

    expect(find.text('Mohamed Adel'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);

    await expectLater(
      find.byType(AccountScreen),
      matchesGoldenFile('goldens/account_en.png'),
    );
  });
}
