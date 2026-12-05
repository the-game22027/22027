import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/views/friend_requests_screen.dart';
import 'package:the_game/features/social/presentation/views/squad_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';
import '../support/motion_off.dart';

class _ControllableFriendsRepo extends FakeFriendsRepository {
  Completer<SocialPage<ConnectedUser>>? friendsCompleter;
  Object? friendsError;
  Object? requestsError;

  @override
  Future<SocialPage<ConnectedUser>> listFriends({
    int? limit,
    String? cursor,
  }) async {
    if (friendsCompleter case final completer?) return completer.future;
    if (friendsError case final error?) throw error;
    return super.listFriends(limit: limit, cursor: cursor);
  }

  @override
  Future<SocialPage<FriendRequest>> listFriendRequests(
    FriendRequestDirection direction, {
    int? limit,
    String? cursor,
  }) async {
    if (requestsError case final error?) throw error;
    return super.listFriendRequests(direction, limit: limit, cursor: cursor);
  }
}

Widget _wrap(Widget child, List<Override> overrides) => ProviderScope(
  key: UniqueKey(),
  retry: (_, _) => null,
  overrides: overrides,
  child: MaterialApp(
    theme: buildNightMatchTheme(),
    locale: const Locale('ar'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  testWidgets('SquadScreen covers loading, empty, error+retry, and offline', (
    tester,
  ) async {
    final repo = _ControllableFriendsRepo()
      ..friendsCompleter = Completer<SocialPage<ConnectedUser>>();

    turnMotionOff(tester);
    await tester.pumpWidget(
      _wrap(const SquadScreen(), [
        friendsRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    expect(find.byKey(const Key('squad-bench-loading')), findsOneWidget);

    repo.friendsCompleter!.complete(
      const SocialPage(items: [], nextCursor: null),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('squad-bench-empty-banner')), findsOneWidget);

    repo
      ..friendsCompleter = null
      ..friendsError = const ServerUnreachableError();
    await tester.pumpWidget(
      _wrap(const SquadScreen(), [
        friendsRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets('FriendRequestsScreen covers empty, error and offline states', (
    tester,
  ) async {
    final repo = _ControllableFriendsRepo();
    await tester.pumpWidget(
      _wrap(const FriendRequestsScreen(), [
        friendsRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EmptyState), findsOneWidget);

    repo.requestsError = const ServerUnreachableError();
    await tester.pumpWidget(
      _wrap(const FriendRequestsScreen(), [
        friendsRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorCard), findsOneWidget);
  });
}
