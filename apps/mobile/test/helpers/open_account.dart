import 'package:flutter_test/flutter_test.dart';

/// Opens the account screen the way a player does: the avatar of the top bar opens the side
/// menu, then its first row.
Future<void> openAccountFromSideMenu(WidgetTester tester) async {
  await tester.tap(
    find.bySemanticsLabel(RegExp(r'^(Menu and your account|القايمة وحسابك)$')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining(RegExp(r'^(My account|حسابي)$')));
  await tester.pumpAndSettle();
}
