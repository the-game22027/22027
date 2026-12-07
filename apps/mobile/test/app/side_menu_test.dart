import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/app/shell/side_menu/side_menu_content.dart';
import 'package:the_game/app/shell/side_menu/side_menu_language_toggle.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/side_menu_frame.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/models/player_session.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/account/presentation/view_models/sessions_view_model.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_queries.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../helpers/test_overrides.dart';

class _FakeProfile extends ProfileViewModel {
  @override
  Future<PlayerAccountProfile> build() async => const PlayerAccountProfile(
    userId: 'u-1',
    displayName: 'محمد عادل',
    username: 'm_adel',
    locale: 'ar',
  );
}

class _FakeSessions extends SessionsViewModel {
  @override
  Future<List<PlayerSession>> build() async => [
    for (final id in ['s-1', 's-2'])
      PlayerSession(
        id: id,
        deviceName: null,
        platform: null,
        lastUsedAt: null,
        isThisDevice: id == 's-1',
      ),
  ];
}

Future<void> _pumpMenu(WidgetTester tester, {required Locale locale}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final key = GlobalKey<ScaffoldState>();
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          key: key,
          endDrawer: const SideMenuFrame(content: SideMenuContent()),
          body: const SizedBox.expand(),
        ),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) =>
            const Scaffold(body: Text('ACCOUNT_SCREEN')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...await createTestOverrides(savedLanguageCode: locale.languageCode),
        profileViewModelProvider.overrideWith(_FakeProfile.new),
        sessionsViewModelProvider.overrideWith(_FakeSessions.new),
        friendsProvider.overrideWith(
          (ref) async => SocialPage(
            items: [
              for (var i = 0; i < 8; i++)
                ConnectedUser(
                  user: PublicUser(id: 'f-$i', displayName: 'Friend $i'),
                  since: DateTime(2026),
                ),
            ],
            nextCursor: null,
          ),
        ),
        myRankProvider.overrideWith(
          (ref, selection) async => MyRank(
            rank: selection.kind == LeaderboardKind.weekly ? 42 : null,
            points: 124,
            around: const [],
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  key.currentState!.openEndDrawer();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the side menu holds the card, the invite and the list', (
    tester,
  ) async {
    await _pumpMenu(tester, locale: const Locale('ar'));
    expect(find.text('محمد عادل'), findsOneWidget);
    expect(find.text('@m_adel'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('124'), findsOneWidget);
    expect(find.text('#42'), findsOneWidget);
    expect(find.text('ادعي صحابك'), findsOneWidget);
    for (final label in [
      'حسابي',
      'الدوريات',
      'الأجهزة',
      'الإعدادات',
      'اللغة',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    // The language is a row of the list with its own toggle, not a page behind the settings.
    expect(find.byType(SideMenuLanguageToggle), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    await expectLater(
      find.byType(SideMenuFrame),
      matchesGoldenFile('goldens/side_menu_ar.png'),
    );
  });

  testWidgets('a press on the language row flips the app at once, and back', (
    tester,
  ) async {
    await _pumpMenu(tester, locale: const Locale('ar'));
    await tester.tap(find.text('اللغة'));
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SideMenuFrame)),
    );
    expect(container.read(appLanguageControllerProvider), AppLanguage.english);

    await tester.pumpAndSettle();
    await tester.tap(find.text('اللغة'));
    await tester.pump();
    expect(container.read(appLanguageControllerProvider), AppLanguage.arabic);
  });

  testWidgets('tapping the avatar opens the account screen', (tester) async {
    await _pumpMenu(tester, locale: const Locale('ar'));
    await tester.tap(find.byKey(const Key('side-menu-avatar-button')));
    await tester.pumpAndSettle();
    expect(find.text('ACCOUNT_SCREEN'), findsOneWidget);
  });

  testWidgets('the side menu reads left to right in English', (tester) async {
    await _pumpMenu(tester, locale: const Locale('en'));
    expect(find.text('Invite your friends'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    await expectLater(
      find.byType(SideMenuFrame),
      matchesGoldenFile('goldens/side_menu_en.png'),
    );
  });
}
