import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/match_card.dart';
import 'package:the_game/core/design/components/match_card_group.dart';

MatchCard _embeddedMatch({
  required String homeName,
  required String awayName,
  MatchCardState state = MatchCardState.open,
  VoidCallback? onTap,
  VoidCallback? onIncrementHome,
}) => MatchCard(
  state: state,
  homeName: homeName,
  awayName: awayName,
  homeCode: 'HOM',
  awayCode: 'AWY',
  kickoffLabel: '10:00 PM',
  pillLabel: 'Open',
  footerText: 'Tap + to predict',
  onTap: onTap,
  onIncrementHome: onIncrementHome,
  isEmbedded: true,
);

Widget _wrap(Widget child) => MaterialApp(
  theme: buildNightMatchTheme(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('renders no dotted divider for a single match', (tester) async {
    await tester.pumpWidget(
      _wrap(
        MatchCardGroup(
          children: [_embeddedMatch(homeName: 'Al Ahly', awayName: 'Zamalek')],
        ),
      ),
    );

    expect(find.byType(DottedDivider), findsNothing);
    expect(find.byType(MatchCard), findsOneWidget);
  });

  testWidgets('separates N grouped matches with N - 1 dotted dividers', (
    tester,
  ) async {
    final tapped = <String>[];
    var incremented = 0;

    await tester.pumpWidget(
      _wrap(
        MatchCardGroup(
          children: [
            _embeddedMatch(
              homeName: 'Barcelona',
              awayName: 'Bayern',
              onTap: () => tapped.add('barca'),
              onIncrementHome: () => incremented++,
            ),
            _embeddedMatch(
              homeName: 'Real Madrid',
              awayName: 'Liverpool',
              onTap: () => tapped.add('real'),
            ),
            _embeddedMatch(
              homeName: 'Pyramids',
              awayName: 'Al Masry',
              state: MatchCardState.cancelled,
              onTap: () => tapped.add('pyramids'),
            ),
          ],
        ),
      ),
    );

    expect(find.byType(DottedDivider), findsNWidgets(2));
    expect(find.byType(MatchCard), findsNWidgets(3));

    await tester.tap(find.text('Real Madrid'));
    await tester.pump();
    expect(tapped, ['real']);

    await tester.tap(find.text('+').first);
    await tester.pump();
    expect(incremented, 1);

    final cancelledOpacity = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(MatchCard).last,
        matching: find.byType(Opacity),
      ),
    );
    expect(cancelledOpacity.opacity, 0.6);
  });
}
