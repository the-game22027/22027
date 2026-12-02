import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

import '../../support/battle_session_harness.dart';
import 'auction_screen_fixtures.dart';

/// Shows [round] on the AUCTION screen and compares it with `goldens/auction_<name>_<lang>.png`.
Future<void> expectAuctionGolden(
  WidgetTester tester,
  Locale locale,
  String name,
  CurrentRound round,
) async {
  final isAr = locale.languageCode == 'ar';
  final show = await pumpAuctionScreen(
    tester,
    BattleSessionHarness(),
    locale: locale,
  );
  await show(buildAuctionBattleState(isArabic: isAr, currentRound: round));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/auction_${name}_${locale.languageCode}.png'),
  );
}
