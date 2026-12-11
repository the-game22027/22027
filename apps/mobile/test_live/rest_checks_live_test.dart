// REST endpoints of every finished backend feature, called through the app's repositories
// against the local backend, so each real response goes through the generated client and the
// app's mapping. Two fresh dev players per run. Run by hand, see test_live/README.md.
@Tags(['live'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/leaderboards_providers.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/social_providers.dart';

import 'live_backend.dart';

void main() {
  setUpAll(stopUnlessLiveBackendIsReachable);

  test('profile: read it, rename, read the new name back', () async {
    final player = await signInFreshLivePlayer('rest-profile');
    final profiles = player.read(profileRepositoryProvider);

    final profile = await profiles.fetchPlayerAccountProfile();
    expect(profile.userId, player.userId);
    expect(
      profile.locale,
      'en',
      reason: 'a new account takes the app language',
    );

    final newName = '${player.displayName} renamed';
    final saved = await profiles.updatePlayerAccountProfile(
      ProfileChanges(displayName: newName),
    );
    expect(saved.displayName, newName);
    expect((await profiles.fetchPlayerAccountProfile()).displayName, newName);
  });

  test('sessions: the list shows this device', () async {
    final player = await signInFreshLivePlayer('rest-sessions');

    final sessions = await player
        .read(sessionsRepositoryProvider)
        .fetchSignedInSessions();

    expect(sessions.where((session) => session.isThisDevice), hasLength(1));
  });

  test(
    'predictions: the week offers a match, submit a score and read it back',
    () async {
      final player = await signInFreshLivePlayer('rest-predictions');
      final hub = player.read(matchesHubRepositoryProvider);

      expect(await hub.fetchActiveCompetitions(), isNotEmpty);
      final week = await hub.fetchPredictionWeek();
      final match = [
        for (final day in week.days) ...day.matches,
      ].where((match) => match.isPredictable).firstOrNull;
      if (match == null) {
        fail(
          'no predictable match in the mock data; '
          'play time forward with `npm run cli -- mock:run-day`',
        );
      }
      final bundle = await hub.fetchMatchDetails(match.id);
      expect(bundle.match.id, match.id);

      expect(await hub.fetchOwnPrediction(match.id), isNull);
      final submitted = await hub.submitExactScorePrediction(
        matchId: match.id,
        homeGoals: 2,
        awayGoals: 1,
      );
      expect(submitted.isLocked, isFalse);

      final readBack = (await hub.fetchOwnPrediction(match.id))!;
      expect((readBack.homeGoals, readBack.awayGoals), (2, 1));
    },
  );

  test(
    'social: search, friend request round trip, unfriend, then block and unblock',
    () async {
      final alice = await signInFreshLivePlayer('rest-social-a');
      final bob = await signInFreshLivePlayer('rest-social-b');
      final aliceFriends = alice.read(friendsRepositoryProvider);
      final bobFriends = bob.read(friendsRepositoryProvider);
      final aliceDirectory = alice.read(userDirectoryRepositoryProvider);
      final aliceBlocks = alice.read(blocksRepositoryProvider);

      final found = await aliceDirectory.searchUsers(bob.displayName);
      expect(found.items.map((user) => user.id), [bob.userId]);
      expect(
        (await aliceDirectory.fetchUserProfile(bob.userId)).relationship,
        UserRelationship.none,
      );

      final request = await aliceFriends.sendFriendRequest(bob.userId);
      expect(request.status, FriendRequestStatus.pending);
      expect((request.from.id, request.to.id), (alice.userId, bob.userId));
      expect(
        (await aliceFriends.listFriendRequests(
          FriendRequestDirection.outgoing,
        )).items.map((request) => request.id),
        contains(request.id),
      );
      final incoming = await bobFriends.listFriendRequests(
        FriendRequestDirection.incoming,
      );
      expect(incoming.items.map((request) => request.id), contains(request.id));
      expect(
        (await aliceDirectory.fetchUserProfile(bob.userId)).relationship,
        UserRelationship.requestSent,
      );

      final accepted = await bobFriends.acceptFriendRequest(request.id);
      expect(accepted.status, FriendRequestStatus.accepted);
      expect(
        (await aliceFriends.listFriends()).items.map(
          (friend) => friend.user.id,
        ),
        [bob.userId],
      );
      expect(
        (await bobFriends.listFriends()).items.map((friend) => friend.user.id),
        [alice.userId],
      );
      expect(
        (await aliceDirectory.fetchUserProfile(bob.userId)).relationship,
        UserRelationship.friends,
      );

      await aliceFriends.removeFriend(bob.userId);
      expect((await aliceFriends.listFriends()).items, isEmpty);

      await aliceBlocks.blockUser(bob.userId);
      expect(
        (await aliceBlocks.listBlockedUsers()).items.map(
          (blocked) => blocked.user.id,
        ),
        [bob.userId],
      );
      expect(
        (await aliceDirectory.searchUsers(bob.displayName)).items,
        isEmpty,
      );
      await expectLater(
        aliceDirectory.fetchUserProfile(bob.userId),
        throwsA(
          isA<KnownProblemError<SocialFailureReason>>().having(
            (error) => error.reason,
            'reason',
            SocialFailureReason.userNotFound,
          ),
        ),
      );

      await aliceBlocks.unblockUser(bob.userId);
      expect((await aliceBlocks.listBlockedUsers()).items, isEmpty);
      expect(
        (await aliceDirectory.fetchUserProfile(bob.userId)).relationship,
        UserRelationship.none,
      );
    },
  );

  test(
    'friend requests: the addressee declines, a resent one is cancelled',
    () async {
      final alice = await signInFreshLivePlayer('rest-requests-a');
      final bob = await signInFreshLivePlayer('rest-requests-b');
      final aliceFriends = alice.read(friendsRepositoryProvider);
      final bobFriends = bob.read(friendsRepositoryProvider);

      final first = await aliceFriends.sendFriendRequest(bob.userId);
      final declined = await bobFriends.declineFriendRequest(first.id);
      expect(declined.status, FriendRequestStatus.declined);
      expect(
        (await bobFriends.listFriendRequests(
          FriendRequestDirection.incoming,
        )).items,
        isEmpty,
      );

      final second = await aliceFriends.sendFriendRequest(bob.userId);
      expect(second.id, isNot(first.id));
      await aliceFriends.cancelFriendRequest(second.id);
      expect(
        (await bobFriends.listFriendRequests(
          FriendRequestDirection.incoming,
        )).items,
        isEmpty,
      );
      expect(
        (await alice
                .read(userDirectoryRepositoryProvider)
                .fetchUserProfile(bob.userId))
            .relationship,
        UserRelationship.none,
      );
      expect((await aliceFriends.listFriends()).items, isEmpty);
    },
  );

  test(
    'leaderboards: periods, a BATTLES page and my rank for every kind',
    () async {
      final player = await signInFreshLivePlayer('rest-leaderboards');
      final leaderboards = player.read(leaderboardsRepositoryProvider);

      for (final kind in LeaderboardKind.values) {
        final periods = await leaderboards.fetchPeriods(kind);
        expect(periods, isNotEmpty, reason: '${kind.wireName} periods');
        expect(periods.first.status, LeaderboardPeriodStatus.open);

        final page = await leaderboards.fetchPage(
          kind: kind,
          category: LeaderboardCategory.battles,
        );
        expect(page.category, LeaderboardCategory.battles);
        expect(page.period.key, periods.first.key);

        final myRank = await leaderboards.fetchMyRank(
          kind: kind,
          category: LeaderboardCategory.battles,
        );
        expect(myRank.points, 0, reason: 'a new player has no points');
      }
    },
  );

  test(
    'play-state: idle, queued after a REST join, idle again after leaving',
    () async {
      final player = await signInFreshLivePlayer('rest-play-state');
      final playStates = player.read(playStateRepositoryProvider);

      expect((await playStates.fetchPlayState()).isIdle, isTrue);

      final ticket = await playStates.joinMatchmaking(GameType.buzzer);
      addTearDown(playStates.leaveMatchmaking);
      expect(ticket.gameType, GameType.buzzer);
      final queued = await playStates.fetchPlayState();
      await playStates.leaveMatchmaking();

      expect(queued.queuedTicket?.ticketId, ticket.ticketId);
      expect(queued.battleId, isNull);
      expect((await playStates.fetchPlayState()).isIdle, isTrue);
    },
  );
}
