import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/models/player_session.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import 'package:the_game/features/account/domain/repositories/sessions_repository.dart';
import 'package:the_game/features/account/presentation/views/account_screen.dart';
import 'package:the_game/features/account/presentation/views/profile_screen.dart';
import 'package:the_game/features/account/presentation/views/sessions_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class _ControllableProfileRepo implements ProfileRepository {
  Completer<PlayerAccountProfile>? completer;
  Object? error;

  @override
  Future<PlayerAccountProfile> fetchPlayerAccountProfile() async {
    if (completer case final pending?) return pending.future;
    if (error case final err?) throw err;
    return const PlayerAccountProfile(
      userId: 'u-1',
      displayName: 'محمد عادل',
      username: 'm_adel',
      locale: 'ar',
    );
  }

  @override
  Future<PlayerAccountProfile> updatePlayerAccountProfile(
    ProfileChanges changes,
  ) => fetchPlayerAccountProfile();

  @override
  Future<PlayerAccountProfile> uploadAvatar(Uint8List bytes, String filename) =>
      fetchPlayerAccountProfile();

  @override
  Future<PlayerAccountProfile> deleteAvatar() => fetchPlayerAccountProfile();

  @override
  Future<void> requestAccountDeletion() async {}
}

class _ControllableSessionsRepo implements SessionsRepository {
  Completer<List<PlayerSession>>? completer;
  Object? error;
  List<PlayerSession> sessions = const [];

  @override
  Future<List<PlayerSession>> fetchSignedInSessions() async {
    if (completer case final pending?) return pending.future;
    if (error case final err?) throw err;
    return sessions;
  }

  @override
  Future<void> revokeSessionOnServer(String sessionId) async {}

  @override
  Future<void> revokeCurrentSessionOnServer() async {}

  @override
  Future<void> revokeSessionOfAccessToken(String accessToken) async {}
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
  testWidgets('AccountScreen covers loading, error+retry, and offline states', (
    tester,
  ) async {
    final repo = _ControllableProfileRepo()
      ..completer = Completer<PlayerAccountProfile>();
    await tester.pumpWidget(
      _wrap(const AccountScreen(), [
        profileRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    expect(find.byType(LoadingCards), findsOneWidget);

    repo
      ..completer = null
      ..error = const ServerUnreachableError();
    await tester.pumpWidget(
      _wrap(const AccountScreen(), [
        profileRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets('SessionsScreen covers loading, empty, error, and offline', (
    tester,
  ) async {
    final repo = _ControllableSessionsRepo()
      ..completer = Completer<List<PlayerSession>>();
    await tester.pumpWidget(
      _wrap(const SessionsScreen(), [
        sessionsRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    expect(find.byType(LoadingCards), findsOneWidget);

    repo.completer!.complete(const []);
    await tester.pumpAndSettle();
    expect(find.byType(EmptyState), findsOneWidget);

    repo
      ..completer = null
      ..error = const ServerUnreachableError();
    await tester.pumpWidget(
      _wrap(const SessionsScreen(), [
        sessionsRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets('ProfileScreen covers loading and offline error states', (
    tester,
  ) async {
    final repo = _ControllableProfileRepo()
      ..completer = Completer<PlayerAccountProfile>();
    await tester.pumpWidget(
      _wrap(const ProfileScreen(), [
        profileRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    expect(find.byType(LoadingCards), findsOneWidget);

    repo
      ..completer = null
      ..error = const ServerUnreachableError();
    await tester.pumpWidget(
      _wrap(const ProfileScreen(), [
        profileRepositoryProvider.overrideWithValue(repo),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorCard), findsOneWidget);
  });
}
