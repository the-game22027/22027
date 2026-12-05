import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/icons/world_art_cache.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/view_models/network_view_model.dart';
import 'package:the_game/features/social/presentation/views/network_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

const _me = PublicUser(id: 'me', displayName: 'Me');

FriendRequest _req(
  String id,
  String uid,
  String name,
  String handle, {
  bool out = false,
}) {
  final other = PublicUser(id: uid, displayName: name, username: handle);
  return FriendRequest(
    id: id,
    from: out ? _me : other,
    to: out ? other : _me,
    status: FriendRequestStatus.pending,
    createdAt: DateTime.utc(2026, 11, 20),
  );
}

ConnectedUser _friend(String id, String name) => ConnectedUser(
  user: PublicUser(id: id, displayName: name),
  since: DateTime.utc(2026, 11, 1),
);

class _ControllableFriendsRepository extends FakeFriendsRepository {
  _ControllableFriendsRepository({
    super.friends,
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
    final ar = locale.languageCode == 'ar';
    return _ControllableFriendsRepository(
      stayLoading: loading,
      friends: [
        _friend('f-1', ar ? 'كريم سامي' : 'Karim Samy'),
        _friend('f-2', ar ? 'عمر حسام' : 'Omar Hossam'),
        _friend('f-3', ar ? 'يوسف مجدي' : 'Youssef Magdy'),
      ],
      incoming: [
        _req('in-1', 'u-1', ar ? 'كريم سامي' : 'Karim Samy', 'karim_10'),
        _req('in-2', 'u-2', ar ? 'يوسف مجدي' : 'Youssef Magdy', 'youssef_m'),
        _req('in-3', 'u-3', ar ? 'نور عاطف' : 'Nour Atef', 'nour_10'),
      ],
      outgoing: [
        _req(
          'out-1',
          'u-4',
          ar ? 'هشام رضا' : 'Hesham Reda',
          'hesham_r',
          out: true,
        ),
        _req(
          'out-2',
          'u-5',
          ar ? 'سلمى فؤاد' : 'Salma Fouad',
          'salma_f',
          out: true,
        ),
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: MediaQuery.paddingOf(
                context,
              ).copyWith(top: AppTopBar.barHeight),
            ),
            child: child!,
          ),
          home: const NetworkScreen(),
        ),
      ),
    );
    final ctx = tester.element(find.byType(NetworkScreen));
    await tester.runAsync(() => WorldArtCache.precacheAll(ctx));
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
