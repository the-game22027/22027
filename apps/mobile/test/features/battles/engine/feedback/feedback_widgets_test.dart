import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/count_up_number.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/shake_on_signal.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/verdict_badge.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// [child] in the app, with reduced motion on or off; set the notifier to rebuild it.
Future<ValueNotifier<Widget>> _pump(
  WidgetTester tester,
  Widget child, {
  bool isMotionReduced = false,
}) async {
  final shown = ValueNotifier(child);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildNightMatchTheme(),
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: isMotionReduced),
        child: app!,
      ),
      home: Center(
        child: ValueListenableBuilder(
          valueListenable: shown,
          builder: (context, widget, _) => widget,
        ),
      ),
    ),
  );
  return shown;
}

double _readScaleOf(WidgetTester tester, Finder child) {
  final scale = tester.widget<Transform>(
    find.ancestor(of: child, matching: find.byType(Transform)).first,
  );
  return scale.transform.getMaxScaleOnAxis();
}

double _readShakeOffset(WidgetTester tester) => tester
    .widget<Transform>(
      find.descendant(
        of: find.byType(ShakeOnSignal),
        matching: find.byType(Transform),
      ),
    )
    .transform
    .getTranslation()
    .x;

void main() {
  testWidgets('a pop grows past its size, then settles', (tester) async {
    const label = Text('الإجابة معاك!');
    await _pump(tester, const PopIn(child: label));
    await tester.pump(const Duration(milliseconds: 210));
    expect(_readScaleOf(tester, find.text('الإجابة معاك!')), greaterThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_readScaleOf(tester, find.text('الإجابة معاك!')), 1);
  });

  testWidgets('reduced motion shows a pop at rest at once', (tester) async {
    await _pump(tester, const PopIn(child: Text('صح!')), isMotionReduced: true);
    expect(_readScaleOf(tester, find.text('صح!')), 1);
  });

  testWidgets('a verdict badge is read out as right or wrong', (tester) async {
    final shown = await _pump(tester, const VerdictBadge(isRight: true));
    expect(find.bySemanticsLabel('إجابة صح'), findsOneWidget);
    shown.value = const VerdictBadge(isRight: false);
    await tester.pump();
    expect(find.bySemanticsLabel('إجابة غلط'), findsOneWidget);
  });

  testWidgets('a shake plays once per new signal, and never under reduced '
      'motion', (tester) async {
    ShakeOnSignal shake(Object? signal) =>
        ShakeOnSignal(signal: signal, child: const Text('بازر!'));
    final shown = await _pump(tester, shake(null));
    shown.value = shake(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(_readShakeOffset(tester), isNot(0));
    await tester.pump(const Duration(milliseconds: 250));
    expect(_readShakeOffset(tester), 0);

    shown.value = shake(1);
    await tester.pump(const Duration(milliseconds: 40));
    expect(_readShakeOffset(tester), 0, reason: 'the same signal again');

    final calm = await _pump(tester, shake(null), isMotionReduced: true);
    calm.value = shake(2);
    await tester.pump(const Duration(milliseconds: 40));
    expect(_readShakeOffset(tester), 0);
  });

  testWidgets('a number counts up from 0, or shows at once', (tester) async {
    const style = TextStyle(fontSize: 20);
    await _pump(
      tester,
      const CountUpNumber(value: 16, prefix: '+', style: style),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('+16'), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('+16'), findsOneWidget);

    await _pump(
      tester,
      const CountUpNumber(
        key: ValueKey('fresh'),
        value: 14,
        prefix: '+',
        style: style,
      ),
      isMotionReduced: true,
    );
    await tester.pump();
    expect(find.text('+14'), findsOneWidget);
  });
}
