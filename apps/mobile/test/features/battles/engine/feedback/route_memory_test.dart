import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/route_memory.dart';

/// Claims the first show of one moment when it mounts, and reports what it got.
class _MomentProbe extends StatefulWidget {
  const _MomentProbe({required this.onClaimed});

  final ValueChanged<bool> onClaimed;

  @override
  State<_MomentProbe> createState() => _MomentProbeState();
}

class _MomentProbeState extends State<_MomentProbe> {
  @override
  void initState() {
    super.initState();
    widget.onClaimed(claimFirstShowOfMoment(context, 'round-result:7'));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  testWidgets('a moment shows first once per route, even when its widget is '
      'rebuilt from scratch, as when the «نكمل» hold opens', (tester) async {
    final claims = <bool>[];
    final isHeld = ValueNotifier(false);
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<bool>(
          valueListenable: isHeld,
          builder: (context, held, _) {
            final probe = _MomentProbe(onClaimed: claims.add);
            return held ? Stack(children: [probe]) : probe;
          },
        ),
      ),
    );
    isHeld.value = true;
    await tester.pump();
    expect(claims, [true, false]);
  });

  testWidgets('a remembered fact is read back on the same route', (
    tester,
  ) async {
    late BuildContext routeContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            routeContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(recallFromRoute(routeContext, 'answer-kind:1'), isNull);
    rememberInRoute(routeContext, 'answer-kind:1', 'CLUB');
    expect(recallFromRoute(routeContext, 'answer-kind:1'), 'CLUB');
  });
}
