import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/open_or_return_to.dart';

Widget _screen(String title, String? opens) => Scaffold(
  body: Column(
    children: [
      Text(title),
      if (opens != null)
        Builder(
          builder: (context) => TextButton(
            key: Key('open-$opens'),
            onPressed: () => context.openOrReturnTo('/$opens'),
            child: Text('to $opens'),
          ),
        ),
    ],
  ),
);

GoRouter _router() => GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/home', builder: (_, _) => _screen('home', 'account')),
    GoRoute(
      path: '/account',
      builder: (_, _) => _screen('account', 'settings'),
    ),
    GoRoute(
      path: '/settings',
      builder: (_, _) => _screen('settings', 'account'),
    ),
  ],
);

int _stackSize(GoRouter router) =>
    router.routerDelegate.currentConfiguration.matches.length;

void main() {
  testWidgets('account → settings → account goes back instead of stacking', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.byKey(const Key('open-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    expect(_stackSize(router), 3);

    await tester.tap(find.byKey(const Key('open-account')));
    await tester.pumpAndSettle();
    expect(find.text('account'), findsOneWidget);
    expect(_stackSize(router), 2);
  });

  testWidgets('a lap of ten rounds keeps the stack at two screens', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.byKey(const Key('open-account')));
    await tester.pumpAndSettle();

    for (var round = 0; round < 10; round++) {
      await tester.tap(find.byKey(const Key('open-settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-account')));
      await tester.pumpAndSettle();
    }
    expect(_stackSize(router), 2);
    expect(find.text('account'), findsOneWidget);
  });

  testWidgets('a screen that is not open yet is pushed', (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.byKey(const Key('open-account')));
    await tester.pumpAndSettle();
    expect(find.text('account'), findsOneWidget);
    expect(_stackSize(router), 2);
  });
}
