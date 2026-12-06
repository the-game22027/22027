import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/presentation/views/squad_screen.dart';
import 'package:the_game/features/social/presentation/widgets/squad_room_invite_banner.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';
import '../support/motion_off.dart';

ConnectedUser _friend(String id, String name) => ConnectedUser(
  user: PublicUser(id: id, displayName: name),
  since: DateTime.utc(2026, 11, 1),
);

void main() {
  testWidgets(
    'bench picking updates readiness chips, CTA count and passes invitees',
    (tester) async {
      final repo = FakeFriendsRepository(
        friends: [
          _friend('u-1', 'كريم سامي'),
          _friend('u-2', 'عمر حسام'),
          _friend('u-3', 'يوسف مجدي'),
        ],
      );
      var joined = false;
      var dismissed = false;
      var openedDiscover = false;
      GameType? openedGame;
      List<String> invitedForGame = const [];
      GameType? guidedGame;
      List<String> createdRoomInvites = const [];
      var joinedByCode = false;

      turnMotionOff(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [friendsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: buildNightMatchTheme(),
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SquadScreen(
              roomInvite: const SquadRoomInvite(
                hostDisplayName: 'محمد عادل',
                summary: 'IMPOSTER · 3 من 8',
              ),
              onJoinRoomInvite: () => joined = true,
              onDismissRoomInvite: () => dismissed = true,
              onOpenDiscover: () => openedDiscover = true,
              onOpenGame: (game, ids) {
                openedGame = game;
                invitedForGame = ids;
              },
              onShowGameGuide: (game) => guidedGame = game,
              onCreateRoom: (ids) => createdRoomInvites = ids,
              onJoinWithCode: () => joinedByCode = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Alone (count = 1): 3+ games need 2, 4+ game needs 3.
      expect(find.text('ناقص 2'), findsNWidgets(2));
      expect(find.text('ناقص 3'), findsOneWidget);

      await tester.tap(find.byKey(const Key('squad-bench-seat-u-1')));
      await tester.tap(find.byKey(const Key('squad-bench-seat-u-2')));
      await tester.pumpAndSettle();

      // Count = 3: UNDERCOVER and SOLO are ready, IMPOSTER needs 1 more.
      expect(find.text('جاهزة لـ 3'), findsNWidgets(2));
      expect(find.text('ناقص 1'), findsOneWidget);

      await tester.tap(find.byKey(const Key('squad-bench-seat-u-3')));
      await tester.pumpAndSettle();
      expect(find.text('جاهزة لـ 4'), findsNWidgets(3));

      await tester.tap(find.byKey(const Key('squad-invite-join')));
      await tester.tap(find.byKey(const Key('squad-invite-dismiss')));
      await tester.tap(find.byKey(const Key('squad-open-discover')));
      await tester.ensureVisible(find.byKey(const Key('squad-game-who-holds')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('squad-guide-UNDERCOVER')));
      await tester.tap(find.byKey(const Key('squad-game-who-holds')));

      await tester.scrollUntilVisible(
        find.byKey(const Key('squad-create-room')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      // Built in the cache area is not yet on screen: bring it in before tapping.
      await tester.ensureVisible(find.byKey(const Key('squad-join-code')));
      await tester.pumpAndSettle();
      expect(find.text('اعمل أوضة لـ 4'), findsOneWidget);
      await tester.tap(find.byKey(const Key('squad-create-room')));
      await tester.tap(find.byKey(const Key('squad-join-code')));

      expect(joined, isTrue);
      expect(dismissed, isTrue);
      expect(openedDiscover, isTrue);
      expect(guidedGame, GameType.whoHolds);
      expect(openedGame, GameType.whoHolds);
      expect(invitedForGame, ['u-1', 'u-2', 'u-3']);
      expect(createdRoomInvites, ['u-1', 'u-2', 'u-3']);
      expect(joinedByCode, isTrue);
    },
  );
}
