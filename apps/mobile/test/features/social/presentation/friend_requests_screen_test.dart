import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/views/friend_requests_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

void main() {
  Future<void> pumpRequests(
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
          home: const FriendRequestsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders Arabic requests and accepts or cancels them', (
    tester,
  ) async {
    final repo = FakeFriendsRepository(
      incoming: [
        FriendRequest(
          id: 'req-1',
          from: const PublicUser(id: 'u-1', displayName: 'كريمة علي'),
          to: const PublicUser(id: 'me', displayName: 'Me'),
          status: FriendRequestStatus.pending,
          createdAt: DateTime.utc(2026, 11, 20),
        ),
        FriendRequest(
          id: 'req-2',
          from: const PublicUser(id: 'u-2', displayName: 'حسن'),
          to: const PublicUser(id: 'me', displayName: 'Me'),
          status: FriendRequestStatus.pending,
          createdAt: DateTime.utc(2026, 11, 19),
        ),
      ],
      outgoing: [
        FriendRequest(
          id: 'req-3',
          from: const PublicUser(id: 'me', displayName: 'Me'),
          to: const PublicUser(id: 'u-3', displayName: 'كريم مصطفى'),
          status: FriendRequestStatus.pending,
          createdAt: DateTime.utc(2026, 11, 18),
        ),
      ],
    );

    await pumpRequests(tester, locale: const Locale('ar'), repo: repo);

    await expectLater(
      find.byType(FriendRequestsScreen),
      matchesGoldenFile('goldens/friend_requests_ar.png'),
    );

    await tester.tap(find.byKey(const Key('accept-request-req-1')));
    await tester.pumpAndSettle();
    expect(repo.acceptedIds, ['req-1']);

    await tester.tap(find.byKey(const Key('cancel-request-req-3')));
    await tester.pumpAndSettle();
    expect(repo.cancelledIds, ['req-3']);
  });

  testWidgets('renders English requests golden', (tester) async {
    final repo = FakeFriendsRepository(
      incoming: [
        FriendRequest(
          id: 'req-1',
          from: const PublicUser(id: 'u-1', displayName: 'Karima Ali'),
          to: const PublicUser(id: 'me', displayName: 'Me'),
          status: FriendRequestStatus.pending,
          createdAt: DateTime.utc(2026, 11, 20),
        ),
      ],
      outgoing: [
        FriendRequest(
          id: 'req-3',
          from: const PublicUser(id: 'me', displayName: 'Me'),
          to: const PublicUser(id: 'u-3', displayName: 'Karim Mostafa'),
          status: FriendRequestStatus.pending,
          createdAt: DateTime.utc(2026, 11, 18),
        ),
      ],
    );

    await pumpRequests(tester, locale: const Locale('en'), repo: repo);

    await expectLater(
      find.byType(FriendRequestsScreen),
      matchesGoldenFile('goldens/friend_requests_en.png'),
    );
  });
}
