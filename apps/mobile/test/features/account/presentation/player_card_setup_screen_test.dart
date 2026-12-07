import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import 'package:the_game/features/account/presentation/views/player_card_setup_screen.dart';
import 'package:the_game/features/account/presentation/widgets/favourite_team_picker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this.profile);

  PlayerAccountProfile profile;

  @override
  Future<PlayerAccountProfile> fetchPlayerAccountProfile() async => profile;

  @override
  Future<PlayerAccountProfile> updatePlayerAccountProfile(
    ProfileChanges changes,
  ) async => profile = profile.copyWith(
    displayName: changes.displayName ?? profile.displayName,
    username: changes.username ?? profile.username,
    favouriteTeamId: changes.removeFavouriteTeam
        ? null
        : (changes.favouriteTeamId ?? profile.favouriteTeamId),
  );

  @override
  Future<PlayerAccountProfile> uploadAvatar(
    Uint8List bytes,
    String filename,
  ) async => profile = profile.copyWith(
    avatarUrl: 'https://media.example.test/avatars/u-1/new.webp',
  );

  @override
  Future<PlayerAccountProfile> deleteAvatar() async =>
      profile = profile.copyWith(avatarUrl: null);

  @override
  Future<void> requestAccountDeletion() async {}
}

const _sampleTeamsAr = [
  FavouriteTeamOption(id: 'ahly', name: 'الأهلي'),
  FavouriteTeamOption(id: 'zamalek', name: 'الزمالك'),
  FavouriteTeamOption(id: 'rma', name: 'ريال مدريد'),
  FavouriteTeamOption(id: 'bar', name: 'برشلونة'),
  FavouriteTeamOption(id: 'liv', name: 'ليفربول'),
  FavouriteTeamOption(id: 'mci', name: 'مانشستر سيتي'),
];

const _sampleTeamsEn = [
  FavouriteTeamOption(id: 'ahly', name: 'Al Ahly'),
  FavouriteTeamOption(id: 'zamalek', name: 'Zamalek'),
  FavouriteTeamOption(id: 'rma', name: 'Real Madrid'),
  FavouriteTeamOption(id: 'bar', name: 'Barcelona'),
  FavouriteTeamOption(id: 'liv', name: 'Liverpool'),
  FavouriteTeamOption(id: 'mci', name: 'Man City'),
];

void main() {
  Future<void> pumpSetup(
    WidgetTester tester, {
    required PlayerAccountProfile profile,
    Locale locale = const Locale('ar'),
    List<FavouriteTeamOption> teams = const [],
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
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlayerCardSetupScreen(teams: teams),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('updates the live preview and flags invalid username format', (
    tester,
  ) async {
    await pumpSetup(
      tester,
      locale: const Locale('en'),
      profile: const PlayerAccountProfile(
        userId: 'u-1',
        displayName: 'Mohamed Adel',
        username: null,
        locale: 'en',
      ),
      teams: _sampleTeamsEn,
    );

    await tester.enterText(
      find.byKey(const Key('profile-username')),
      'bad space',
    );
    await tester.pump();

    expect(find.text('@bad space'), findsOneWidget);
    expect(
      find.text('No spaces — English letters, numbers and _ only.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('favourite-team-picker')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('favourite-team-search')),
      'barc',
    );
    await tester.pump();
    await tester.tap(find.text('Barcelona'));
    await tester.pumpAndSettle();
    expect(find.text('Supports Barcelona'), findsOneWidget);
  });

  testWidgets('matches PlayerCardSetup artboard in Arabic (RTL)', (
    tester,
  ) async {
    await pumpSetup(
      tester,
      locale: const Locale('ar'),
      profile: const PlayerAccountProfile(
        userId: 'u-1',
        displayName: 'محمد عادل',
        username: 'm adel',
        locale: 'ar',
        favouriteTeamId: 'zamalek',
      ),
      teams: _sampleTeamsAr,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/player_card_setup_ar.png'),
    );
  });

  testWidgets('matches PlayerCardSetup artboard in English (LTR)', (
    tester,
  ) async {
    await pumpSetup(
      tester,
      locale: const Locale('en'),
      profile: const PlayerAccountProfile(
        userId: 'u-1',
        displayName: 'Mohamed Adel',
        username: 'm_adel',
        locale: 'en',
        favouriteTeamId: 'zamalek',
      ),
      teams: _sampleTeamsEn,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/player_card_setup_en.png'),
    );
  });
}
