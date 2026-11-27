import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/views/squad_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

void main() {
  final arRepo = FakeFriendsRepository(
    friends: [
      ConnectedUser(
        user: const PublicUser(
          id: 'u-1',
          displayName: 'كريم سامي',
          username: 'karim_10',
        ),
        since: DateTime.utc(2026, 11, 1),
      ),
      ConnectedUser(
        user: const PublicUser(
          id: 'u-2',
          displayName: 'محمد عادل',
          username: 'm_adel',
        ),
        since: DateTime.utc(2026, 11, 2),
      ),
      ConnectedUser(
        user: const PublicUser(
          id: 'u-3',
          displayName: 'سارة',
          username: 'sara_9',
        ),
        since: DateTime.utc(2026, 11, 3),
      ),
    ],
    incoming: [
      FriendRequest(
        id: 'req-1',
        from: const PublicUser(id: 'u-4', displayName: 'كريمة علي'),
        to: const PublicUser(id: 'me', displayName: 'Me'),
        status: FriendRequestStatus.pending,
        createdAt: DateTime.utc(2026, 11, 10),
      ),
      FriendRequest(
        id: 'req-2',
        from: const PublicUser(id: 'u-5', displayName: 'حسن'),
        to: const PublicUser(id: 'me', displayName: 'Me'),
        status: FriendRequestStatus.pending,
        createdAt: DateTime.utc(2026, 11, 11),
      ),
    ],
  );

  final enRepo = FakeFriendsRepository(
    friends: [
      ConnectedUser(
        user: const PublicUser(
          id: 'u-1',
          displayName: 'Karim Samy',
          username: 'karim_10',
        ),
        since: DateTime.utc(2026, 11, 1),
      ),
      ConnectedUser(
        user: const PublicUser(
          id: 'u-2',
          displayName: 'Mohamed Adel',
          username: 'm_adel',
        ),
        since: DateTime.utc(2026, 11, 2),
      ),
    ],
    incoming: [
      FriendRequest(
        id: 'req-1',
        from: const PublicUser(id: 'u-4', displayName: 'Karima Ali'),
        to: const PublicUser(id: 'me', displayName: 'Me'),
        status: FriendRequestStatus.pending,
        createdAt: DateTime.utc(2026, 11, 10),
      ),
    ],
  );

  Future<void> pumpSquad(
    WidgetTester tester, {
    required Locale locale,
    required FakeFriendsRepository repo,
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [friendsRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SquadScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders Arabic squad screen with requests badge and friends', (
    tester,
  ) async {
    await pumpSquad(tester, locale: const Locale('ar'), repo: arRepo);

    expect(find.text('الشلة'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('كريم سامي'), findsOneWidget);

    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_ar.png'),
    );
  });

  testWidgets('renders English squad screen golden', (tester) async {
    await pumpSquad(tester, locale: const Locale('en'), repo: enRepo);

    expect(find.text('Squad'), findsOneWidget);
    expect(find.text('Karim Samy'), findsOneWidget);

    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_en.png'),
    );
  });
}
