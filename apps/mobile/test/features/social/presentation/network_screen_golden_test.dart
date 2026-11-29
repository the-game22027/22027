import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/icons/world_art_cache.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/view_models/network_view_model.dart';
import 'package:the_game/features/social/presentation/views/network_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

FriendRequest _incoming(String id, String fromId, String name, String? handle) {
  return FriendRequest(
    id: id,
    from: PublicUser(id: fromId, displayName: name, username: handle),
    to: const PublicUser(id: 'me', displayName: 'Me'),
    status: FriendRequestStatus.pending,
    createdAt: DateTime.utc(2026, 11, 20),
  );
}

FriendRequest _outgoing(String id, String toId, String name, String? handle) {
  return FriendRequest(
    id: id,
    from: const PublicUser(id: 'me', displayName: 'Me'),
    to: PublicUser(id: toId, displayName: name, username: handle),
    status: FriendRequestStatus.pending,
    createdAt: DateTime.utc(2026, 11, 19),
  );
}

class _ControllableFriendsRepository extends FakeFriendsRepository {
  _ControllableFriendsRepository({
    super.incoming,
    super.outgoing,
    this.stayLoading = false,
  });

  final bool stayLoading;
  bool failOffline = false;

  @override
  Future<SocialPage<FriendRequest>> listFriendRequests(
    FriendRequestDirection direction, {
    int? limit,
    String? cursor,
  }) {
    if (stayLoading) return Completer<SocialPage<FriendRequest>>().future;
    if (failOffline) return Future.error(const ServerUnreachableError());
    return super.listFriendRequests(direction, limit: limit, cursor: cursor);
  }
}

void main() {
  setUp(WorldArtCache.clearForTests);

  _ControllableFriendsRepository makeRepo(
    Locale locale, {
    bool loading = false,
  }) {
    final isAr = locale.languageCode == 'ar';
    return _ControllableFriendsRepository(
      stayLoading: loading,
      incoming: isAr
          ? [
              _incoming('in-1', 'u-1', 'كريم سامي', 'karim_10'),
              _incoming('in-2', 'u-2', 'يوسف مجدي', 'youssef_m'),
              _incoming('in-3', 'u-3', 'نور عاطف', 'nour_10'),
            ]
          : [
              _incoming('in-1', 'u-1', 'Karim Samy', 'karim_10'),
              _incoming('in-2', 'u-2', 'Youssef Magdy', 'youssef_m'),
              _incoming('in-3', 'u-3', 'Nour Atef', 'nour_10'),
            ],
      outgoing: isAr
          ? [
              _outgoing('out-1', 'u-4', 'هشام رضا', 'hesham_r'),
              _outgoing('out-2', 'u-5', 'سلمى فؤاد', 'salma_f'),
            ]
          : [
              _outgoing('out-1', 'u-4', 'Hesham Reda', 'hesham_r'),
              _outgoing('out-2', 'u-5', 'Salma Fouad', 'salma_f'),
            ],
    );
  }

  Future<ProviderContainer> pumpNetwork(
    WidgetTester tester, {
    required Locale locale,
    required _ControllableFriendsRepository repo,
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [friendsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(top: AppTopBar.barHeight),
              ),
              child: child!,
            );
          },
          home: const NetworkScreen(),
        ),
      ),
    );
    final context = tester.element(find.byType(NetworkScreen));
    await tester.runAsync(() => WorldArtCache.precacheAll(context));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  for (final locale in [const Locale('ar'), const Locale('en')]) {
    final tag = locale.languageCode;

    testWidgets('populated golden ($tag)', (tester) async {
      await pumpNetwork(tester, locale: locale, repo: makeRepo(locale));
      await expectLater(
        find.byType(NetworkScreen),
        matchesGoldenFile('goldens/network_populated_$tag.png'),
      );
    });

    testWidgets('empty golden ($tag)', (tester) async {
      await pumpNetwork(
        tester,
        locale: locale,
        repo: _ControllableFriendsRepository(),
      );
      await expectLater(
        find.byType(NetworkScreen),
        matchesGoldenFile('goldens/network_empty_$tag.png'),
      );
    });

    testWidgets('loading golden ($tag)', (tester) async {
      await pumpNetwork(
        tester,
        locale: locale,
        repo: makeRepo(locale, loading: true),
      );
      await expectLater(
        find.byType(NetworkScreen),
        matchesGoldenFile('goldens/network_loading_$tag.png'),
      );
    });

    testWidgets('offline golden ($tag)', (tester) async {
      final repo = makeRepo(locale);
      final container = await pumpNetwork(tester, locale: locale, repo: repo);
      repo.failOffline = true;
      container.read(networkViewModelProvider.notifier).refreshRequests();
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('network-offline-banner')), findsOneWidget);
      await expectLater(
        find.byType(NetworkScreen),
        matchesGoldenFile('goldens/network_offline_$tag.png'),
      );
    });
  }
}
