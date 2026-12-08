import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/icons/world_art_cache.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/presentation/view_models/squad_bench_selection.dart';
import 'package:the_game/features/social/presentation/views/squad_screen.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_seat.dart';
import 'package:the_game/features/social/presentation/widgets/squad_room_invite_banner.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';
import '../support/motion_off.dart';

ConnectedUser _friend(String id, String name, String username) => ConnectedUser(
  user: PublicUser(id: id, displayName: name, username: username),
  since: DateTime.utc(2026, 11, 1),
);

void main() {
  setUp(WorldArtCache.clearForTests);

  final arRepo = FakeFriendsRepository(
    friends: [
      _friend('u-1', 'كريم سامي', 'karim_10'),
      _friend('u-2', 'عمر حسام', 'omar_h'),
      _friend('u-3', 'يوسف مجدي', 'youssef_m'),
      _friend('u-4', 'محمد عادل', 'm_adel'),
      _friend('u-5', 'سارة فؤاد', 'sara_9'),
    ],
  );
  final enRepo = FakeFriendsRepository(
    friends: [
      _friend('u-1', 'Karim Samy', 'karim_10'),
      _friend('u-2', 'Omar Hossam', 'omar_h'),
      _friend('u-3', 'Youssef Magdy', 'youssef_m'),
    ],
  );
  const presence = <String, SquadBenchStatus>{
    'u-1': SquadBenchStatus(presence: SquadBenchPresence.online),
    'u-2': SquadBenchStatus(presence: SquadBenchPresence.online),
    'u-3': SquadBenchStatus(presence: SquadBenchPresence.online),
    'u-4': SquadBenchStatus(presence: SquadBenchPresence.inRoom),
    'u-5': SquadBenchStatus(
      presence: SquadBenchPresence.offline,
      lastSeenLabel: 'من ساعتين',
    ),
  };

  Future<void> pumpSquadGolden(
    WidgetTester tester, {
    required Locale locale,
    required FakeFriendsRepository repo,
    Size physicalSize = const Size(780, 1688),
    double textScale = 1.0,
    SquadRoomInvite? roomInvite,
    Map<String, SquadBenchStatus> statusByUser = const {},
    List<String> initialPicked = const [],
  }) async {
    tester.view
      ..physicalSize = physicalSize
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    turnMotionOff(tester);

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [friendsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    for (final id in initialPicked) {
      container.read(squadBenchSelectionProvider.notifier).pick(id);
    }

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
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            );
          },
          home: SquadScreen(
            roomInvite: roomInvite,
            presenceByUserId: statusByUser,
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(SquadScreen));
    await tester.runAsync(() => WorldArtCache.precacheAll(context));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders Arabic squad golden with invite and picked bench', (
    tester,
  ) async {
    await pumpSquadGolden(
      tester,
      locale: const Locale('ar'),
      repo: arRepo,
      statusByUser: presence,
      initialPicked: const ['u-1', 'u-2'],
      roomInvite: const SquadRoomInvite(
        hostDisplayName: 'محمد عادل',
        summary: 'SUS · 3 من 8 · مستنيك',
      ),
    );
    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_ar.png'),
    );
  });

  testWidgets('renders English squad golden', (tester) async {
    await pumpSquadGolden(
      tester,
      locale: const Locale('en'),
      repo: enRepo,
      initialPicked: const ['u-1', 'u-2'],
      roomInvite: const SquadRoomInvite(
        hostDisplayName: 'Mohamed Adel',
        summary: 'SUS · 3 of 8 · waiting for you',
      ),
    );
    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_en.png'),
    );
  });

  testWidgets('renders Arabic empty bench golden', (tester) async {
    await pumpSquadGolden(
      tester,
      locale: const Locale('ar'),
      repo: FakeFriendsRepository(),
    );
    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_empty_ar.png'),
    );
  });

  testWidgets('renders Arabic squad lower sections golden', (tester) async {
    await pumpSquadGolden(
      tester,
      locale: const Locale('ar'),
      repo: arRepo,
      statusByUser: presence,
      initialPicked: const ['u-1', 'u-2'],
    );
    await tester.drag(find.byType(ListView), const Offset(0, -680));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(SquadScreen),
      matchesGoldenFile('goldens/squad_bottom_ar.png'),
    );
  });

  testWidgets('renders cleanly on narrow phone at 1.3x text scale', (
    tester,
  ) async {
    await pumpSquadGolden(
      tester,
      locale: const Locale('ar'),
      repo: arRepo,
      statusByUser: presence,
      initialPicked: const ['u-1', 'u-2'],
      physicalSize: const Size(720, 1280),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });
}
