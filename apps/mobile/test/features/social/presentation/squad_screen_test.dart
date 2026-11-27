import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/views/squad_screen.dart';
import 'package:the_game/features/social/presentation/widgets/squad_room_invite_banner.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

ConnectedUser _friend(String id, String name, String username) => ConnectedUser(
  user: PublicUser(id: id, displayName: name, username: username),
  since: DateTime.utc(2026, 11, 1),
);

FriendRequest _incoming(String id, String fromId, String name) => FriendRequest(
  id: id,
  from: PublicUser(id: fromId, displayName: name),
  to: const PublicUser(id: 'me', displayName: 'Me'),
  status: FriendRequestStatus.pending,
  createdAt: DateTime.utc(2026, 11, 10),
);

void main() {
  final arRepo = FakeFriendsRepository(
    friends: [
      _friend('u-1', 'كريم سامي', 'karim_10'),
      _friend('u-2', 'محمد عادل', 'm_adel'),
      _friend('u-3', 'سارة', 'sara_9'),
    ],
    incoming: [
      _incoming('req-1', 'u-4', 'كريمة علي'),
      _incoming('req-2', 'u-5', 'حسن'),
    ],
  );
  final enRepo = FakeFriendsRepository(
    friends: [
      _friend('u-1', 'Karim Samy', 'karim_10'),
      _friend('u-2', 'Mohamed Adel', 'm_adel'),
    ],
    incoming: [_incoming('req-1', 'u-4', 'Karima Ali')],
  );

  Future<void> pumpSquad(
    WidgetTester tester, {
    required Locale locale,
    required FakeFriendsRepository repo,
    SquadTab initialTab = SquadTab.friends,
    SquadRoomInvite? roomInvite,
    VoidCallback? onJoinRoomInvite,
    VoidCallback? onDismissRoomInvite,
    ValueChanged<PublicUser>? onPlayWithFriend,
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
          home: SquadScreen(
            initialTab: initialTab,
            roomInvite: roomInvite,
            onJoinRoomInvite: onJoinRoomInvite,
            onDismissRoomInvite: onDismissRoomInvite,
            onPlayWithFriend: onPlayWithFriend,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders Arabic squad screen with banner, tabs and play button', (
    tester,
  ) async {
    var joined = false;
    var dismissed = false;
    PublicUser? playedWith;

    await pumpSquad(
      tester,
      locale: const Locale('ar'),
      repo: arRepo,
      roomInvite: const SquadRoomInvite(
        hostDisplayName: 'محمد عادل',
        summary: 'بازر + خزنة · 3 من 8',
      ),
      onJoinRoomInvite: () => joined = true,
      onDismissRoomInvite: () => dismissed = true,
      onPlayWithFriend: (user) => playedWith = user,
    );

    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_ar.png'),
    );

    await tester.tap(find.byKey(const Key('squad-invite-join')));
    await tester.tap(find.byKey(const Key('squad-invite-dismiss')));
    await tester.tap(find.byKey(const Key('squad-play-u-1')));
    expect(joined, isTrue);
    expect(dismissed, isTrue);
    expect(playedWith?.id, 'u-1');
  });

  testWidgets('renders English squad screen golden', (tester) async {
    await pumpSquad(
      tester,
      locale: const Locale('en'),
      repo: enRepo,
      roomInvite: const SquadRoomInvite(
        hostDisplayName: 'Mohamed Adel',
        summary: 'Buzzer + Vault · 3 of 8',
      ),
    );
    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_en.png'),
    );
  });

  testWidgets('renders Arabic and English leagues empty state goldens', (
    tester,
  ) async {
    await pumpSquad(
      tester,
      locale: const Locale('ar'),
      repo: arRepo,
      initialTab: SquadTab.leagues,
    );
    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_leagues_ar.png'),
    );

    await pumpSquad(
      tester,
      locale: const Locale('en'),
      repo: enRepo,
      initialTab: SquadTab.leagues,
    );
    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_leagues_en.png'),
    );
  });
}
