import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';

import '../../../helpers/component_golden.dart';

void main() {
  testWidgets('offline, loading, server problem and empty match the artboard', (
    tester,
  ) async {
    await pumpComponentsOnPhone(tester, [
      const OfflineBanner(message: 'مفيش نت.. بنحاول نوصل تاني'),
      const LoadingCards(),
      ErrorCard(
        title: 'حصلت مشكلة عندنا',
        message: 'الغلط من عندنا مش من عندك.',
        retryLabel: 'جرّب تاني',
        onRetry: () {},
      ),
      EmptyState(
        title: 'لسه معندكش صحاب',
        message: 'دوّر على صاحبك باليوزرنيم.',
        action: SecondaryButton(label: 'دوّر على صاحب', onPressed: () {}),
      ),
    ], height: 1000);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/status_views_ar.png'),
    );
  });

  testWidgets('the retry button calls back', (tester) async {
    var retries = 0;
    await pumpComponentsOnPhone(tester, [
      ErrorCard(
        title: 't',
        message: 'm',
        retryLabel: 'retry',
        onRetry: () => retries++,
      ),
    ]);
    await tester.tap(find.text('retry'));
    expect(retries, 1);
  });
}
