import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/view_models/squad_bench_selection.dart';
import 'package:the_game/features/social/presentation/views/network_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

class _TestFriendsRepository extends FakeFriendsRepository {
  _TestFriendsRepository({super.incoming, super.outgoing});
  Object? listError;
  Object? actionError;

  @override
  Future<SocialPage<FriendRequest>> listFriendRequests(
    FriendRequestDirection direction, {
    int? limit,
    String? cursor,
  }) async => listError != null
      ? Future.error(listError!)
      : super.listFriendRequests(direction, limit: limit, cursor: cursor);

  @override
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  }) async => actionError != null
      ? Future.error(actionError!)
      : super.sendFriendRequest(userId, idempotencyKey: idempotencyKey);
}

const _me = PublicUser(id: 'me', displayName: 'Me');

FriendRequest _req(String id, String uid, String name, {bool out = false}) {
  final other = PublicUser(id: uid, displayName: name, username: 'u_$uid');
  return FriendRequest(
    id: id,
    from: out ? _me : other,
    to: out ? other : _me,
    status: FriendRequestStatus.pending,
    createdAt: DateTime.utc(2026, 11, 20),
  );
}

void main() {
  Future<ProviderContainer> pumpScreen(
    WidgetTester tester, {
    required _TestFriendsRepository friendsRepo,
    FakeUserDirectoryRepository? directoryRepo,
    ValueNotifier<EdgeInsets>? viewInsets,
    VoidCallback? onOpenSquad,
  }) async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        friendsRepositoryProvider.overrideWithValue(friendsRepo),
        if (directoryRepo != null)
          userDirectoryRepositoryProvider.overrideWithValue(directoryRepo),
      ],
    );
    addTearDown(container.dispose);
    final insets = viewInsets ?? ValueNotifier(EdgeInsets.zero);
    if (viewInsets == null) addTearDown(insets.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ValueListenableBuilder<EdgeInsets>(
          valueListenable: insets,
          builder: (_, value, child) => MaterialApp(
            theme: buildNightMatchTheme(),
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (ctx, c) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(viewInsets: value),
              child: c!,
            ),
            home: child,
          ),
          child: NetworkScreen(onOpenSquad: onOpenSquad),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('accept keeps row with play CTA; decline and cancel call repo', (
    tester,
  ) async {
    var openedSquad = false;
    final repo = _TestFriendsRepository(
      incoming: [_req('in-1', 'u-1', 'كريم'), _req('in-2', 'u-2', 'يوسف')],
      outgoing: [_req('out-1', 'u-3', 'هشام', out: true)],
    );
    final container = await pumpScreen(
      tester,
      friendsRepo: repo,
      onOpenSquad: () => openedSquad = true,
    );
    await tester.tap(find.byKey(const Key('network-accept-in-1')));
    await tester.pumpAndSettle();
    expect(repo.acceptedIds, ['in-1']);
    expect(find.byKey(const Key('network-play-with-u-1')), findsOneWidget);
    expect(find.byKey(const Key('network-squad-summary-card')), findsOneWidget);
    final friends = await container.read(friendsProvider.future);
    expect(friends.items.map((f) => f.user.id), ['u-1']);
    await tester.tap(find.byKey(const Key('network-play-with-u-1')));
    await tester.pumpAndSettle();
    expect(openedSquad, isTrue);
    expect(container.read(squadBenchSelectionProvider), {'u-1'});
    await tester.tap(find.byKey(const Key('network-decline-in-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('network-cancel-out-1')));
    await tester.pumpAndSettle();
    expect(repo.declinedIds, ['in-2']);
    expect(repo.cancelledIds, ['out-1']);
    expect(find.byKey(const Key('network-incoming-in-1')), findsOneWidget);
  });

  testWidgets('search finds players, sends request, and surfaces refusal', (
    tester,
  ) async {
    final repo = _TestFriendsRepository();
    final directory = FakeUserDirectoryRepository(
      searchResults: const [
        PublicUser(id: 'u-9', displayName: 'محمد صلاح', username: 'mo_salah'),
      ],
    );
    await pumpScreen(tester, friendsRepo: repo, directoryRepo: directory);

    await tester.enterText(
      find.byKey(const Key('network-search-input')),
      'salah',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('search-user-u-9')), findsOneWidget);
    repo.actionError = const KnownProblemError(
      SocialFailureReason.friendRequestExists,
      ApiProblem(status: 409, code: 'FRIEND_REQUEST_EXISTS'),
    );
    await tester.tap(find.byKey(const Key('search-action-u-9')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(TopNotice.cardKey), findsOneWidget);
    repo.actionError = null;
    await tester.tap(find.byKey(const Key('search-action-u-9')));
    await tester.pumpAndSettle();
    expect(repo.sentToUserIds, ['u-9']);
    await tester.tap(find.byKey(const Key('network-search-clear')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('network-outgoing-req-new-u-9')),
      findsOneWidget,
    );
  });

  testWidgets('world stays still when keyboard opens and error retries', (
    tester,
  ) async {
    final repo = _TestFriendsRepository()
      ..listError = const UnexpectedResponseError('server failure');
    final insets = ValueNotifier<EdgeInsets>(EdgeInsets.zero);
    addTearDown(insets.dispose);
    await pumpScreen(tester, friendsRepo: repo, viewInsets: insets);
    final closedRect = tester.getRect(find.byType(WorldArt));
    expect(find.byType(ErrorCard), findsOneWidget);
    insets.value = const EdgeInsets.only(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(WorldArt)), closedRect);
    insets.value = EdgeInsets.zero;
    await tester.pumpAndSettle();
    repo.listError = null;
    await tester.tap(
      find.descendant(
        of: find.byType(ErrorCard),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('network-empty-view')), findsOneWidget);
  });
}
